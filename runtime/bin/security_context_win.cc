// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#if !defined(DART_IO_SECURE_SOCKET_DISABLED)

// Exposes CERT_CHAIN_PARA::dwUrlRetrievalTimeout; must precede the first
// (possibly transitive) include of wincrypt.h. Unused extra fields must be
// zeroed. See:
// https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/ns-wincrypt-cert_chain_para
#if defined(_WIN32) && !defined(CERT_CHAIN_PARA_HAS_EXTRA_FIELDS)
#define CERT_CHAIN_PARA_HAS_EXTRA_FIELDS
#endif

#include "platform/globals.h"
#if defined(DART_HOST_OS_WINDOWS)

#include "bin/security_context.h"

#include <openssl/err.h>
#include <openssl/mem.h>
#include <openssl/pool.h>
#include <openssl/ssl.h>
#include <openssl/x509.h>
#include <openssl/x509v3.h>
#include <wincrypt.h>
// wincrypt.h defines ASN.1 struct ID macros (e.g. `#define X509_NAME
// ((LPCSTR)7)`) that collide with BoringSSL type names.
#undef OCSP_REQUEST
#undef OCSP_RESPONSE
#undef PKCS7_SIGNER_INFO
#undef X509_EXTENSIONS
#undef X509_NAME

#include <memory>
#include <type_traits>

#include "bin/secure_socket_filter.h"
#include "bin/secure_socket_utils.h"
#include "bin/socket_base.h"
#include "bin/utils.h"
#include "platform/syslog.h"

#if !defined(DART_TARGET_OS_WINDOWS_UWP)
#pragma comment(lib, "crypt32.lib")
#endif

namespace dart {
namespace bin {

const intptr_t SSLCertContext::kApproximateSize = sizeof(SSLCertContext);

#if !defined(DART_TARGET_OS_WINDOWS_UWP)

struct CertContextDeleter {
  void operator()(PCCERT_CONTEXT cert_context) const {
    CertFreeCertificateContext(cert_context);
  }
};
using ScopedCertContext =
    std::unique_ptr<const CERT_CONTEXT, CertContextDeleter>;

struct CertChainContextDeleter {
  void operator()(PCCERT_CHAIN_CONTEXT chain_context) const {
    CertFreeCertificateChain(chain_context);
  }
};
using ScopedCertChainContext =
    std::unique_ptr<const CERT_CHAIN_CONTEXT, CertChainContextDeleter>;

struct CertStoreDeleter {
  void operator()(HCERTSTORE store) const { CertCloseStore(store, 0); }
};
using ScopedCertStore =
    std::unique_ptr<std::remove_pointer<HCERTSTORE>::type, CertStoreDeleter>;

// Verifies the peer chain against the certificates in SSL_CTX_get_cert_store
// (from setTrustedCertificates[Bytes], --root-certs-file or
// --root-certs-cache), including the host name or IP check that
// SSLFilter::Connect configured on SSL_get0_param(ssl).
//
// This uses BoringSSL's X509_verify_cert rather than a CryptoAPI chain engine
// with hExclusiveRoot because the store can change at any time and, with
// --root-certs-cache, is a hash directory read on demand; neither maps onto
// an HCERTSTORE snapshot. It also keeps the semantics custom contexts have on
// Linux and Android (e.g. X509_V_FLAG_PARTIAL_CHAIN, which SSLFilter::Connect
// sets for clients) without Windows policy layered on top.
//
// The X509_STORE_CTX setup mirrors BoringSSL's
// ssl_crypto_x509_session_verify_cert_chain
// (third_party/boringssl/src/ssl/ssl_x509.cc), except that it deliberately
// does not install the SSL's verify callback,
// SSLCertContext::CertificateCallback: badCertificateCallback must run only
// once, from Dart, after every verifier has rejected the chain.
static bool VerifyCustomStore(SSL* ssl,
                              X509* leaf_cert,
                              STACK_OF(X509) * chain,
                              bool is_client) {
  SSL_CTX* ssl_ctx = SSL_get_SSL_CTX(ssl);
  X509_STORE* store = SSL_CTX_get_cert_store(ssl_ctx);
  ASSERT(store != nullptr);

  bssl::UniquePtr<X509_STORE_CTX> store_ctx(X509_STORE_CTX_new());
  if (store_ctx == nullptr) {
    ERR_clear_error();
    return false;
  }
  if (!X509_STORE_CTX_init(store_ctx.get(), store, leaf_cert, chain) ||
      !X509_STORE_CTX_set_ex_data(store_ctx.get(),
                                  SSL_get_ex_data_X509_STORE_CTX_idx(), ssl) ||
      !X509_STORE_CTX_set_default(store_ctx.get(),
                                  is_client ? "ssl_server" : "ssl_client") ||
      !X509_VERIFY_PARAM_set1(X509_STORE_CTX_get0_param(store_ctx.get()),
                              SSL_get0_param(ssl))) {
    ERR_clear_error();
    return false;
  }

  const int result = X509_verify_cert(store_ctx.get());
  // Clear any errors pushed onto the thread-local error queue (see
  // CertificateVerificationCallback in security_context.cc).
  ERR_clear_error();
  return result == 1;
}

// Matches the leaf against the host name or IP literal with X509_check_host or
// X509_check_ip_asc, chosen by IsValidAddress and with the same (zero)
// hostflags that SSLFilter::Connect sets for X509_verify_cert, so names match
// identically for defaultContext and custom contexts. Always succeeds on the
// server side, where client certificates are not name-checked.
//
// Sets `*out_cn_fallback` if the DNS name matched only via the Subject CN,
// which X509_check_host allows when the leaf has no subjectAltName extension
// (https://crbug.com/boringssl/464). VerifyCertificateChain uses it to reject
// such leaves under name-constrained CAs.
static bool VerifyHostName(SSLFilter* filter,
                           X509* leaf_cert,
                           bool* out_cn_fallback) {
  *out_cn_fallback = false;
  if (!filter->is_client()) {
    return true;
  }
  const char* hostname = filter->hostname();
  if (hostname == nullptr) {
    return false;
  }
  if (SocketBase::IsValidAddress(hostname)) {
    return X509_check_ip_asc(leaf_cert, hostname, 0) == 1;
  }
  const size_t hostname_len = strlen(hostname);
  if (X509_check_host(leaf_cert, hostname, hostname_len, 0, nullptr) != 1) {
    return false;
  }
  *out_cn_fallback =
      X509_check_host(leaf_cert, hostname, hostname_len,
                      X509_CHECK_FLAG_NEVER_CHECK_SUBJECT, nullptr) != 1;
  return true;
}

// Returns a CryptoAPI context for the peer's leaf whose hCertStore also holds
// the peer's intermediates and the certificates in SSL_CTX_get_cert_store, so
// one handle carries everything TrustEvaluateHandler needs. Returns nullptr on
// failure, e.g. if CryptoAPI cannot parse the leaf.
//
// Because the store is opened with CERT_STORE_DEFER_CLOSE_UNTIL_LAST_FREE_FLAG,
// the CertCloseStore at scope exit only drops this function's handle; the
// store stays open until the last context obtained from it (in practice the
// returned leaf) is freed. See dwFlags and the CertCloseStore remarks:
// https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/nf-wincrypt-certopenstore#parameters
// https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/nf-wincrypt-certclosestore#remarks
static ScopedCertContext CreateCertContextWithChain(SSL* ssl) {
  const STACK_OF(CRYPTO_BUFFER)* chain = SSL_get0_peer_certificates(ssl);
  if (chain == nullptr || sk_CRYPTO_BUFFER_num(chain) == 0) {
    return nullptr;
  }

  ScopedCertStore store(
      CertOpenStore(CERT_STORE_PROV_MEMORY, 0, NULL,
                    CERT_STORE_DEFER_CLOSE_UNTIL_LAST_FREE_FLAG, nullptr));
  if (store == nullptr) {
    return nullptr;
  }

  ScopedCertContext leaf_context(nullptr);
  for (size_t i = 0; i < sk_CRYPTO_BUFFER_num(chain); ++i) {
    const CRYPTO_BUFFER* buf = sk_CRYPTO_BUFFER_value(chain, i);
    PCCERT_CONTEXT added_context = nullptr;
    if (!CertAddEncodedCertificateToStore(
            store.get(), X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
            CRYPTO_BUFFER_data(buf), static_cast<DWORD>(CRYPTO_BUFFER_len(buf)),
            CERT_STORE_ADD_ALWAYS, i == 0 ? &added_context : nullptr)) {
      if (i == 0) {
        return nullptr;
      }
      // Ignore unparseable extra intermediates sent by the peer, matching
      // Chromium's InvalidIntermediateBehavior::kIgnore.
      continue;
    }
    if (i == 0) {
      leaf_context.reset(added_context);
    }
  }

  // Also add the certificates from SSL_CTX_get_cert_store so CryptoAPI can use
  // custom intermediates to reach a Windows root. hAdditionalStore only
  // supplies path-building candidates; nothing in it becomes a trust anchor.
  SSL_CTX* ssl_ctx = SSL_get_SSL_CTX(ssl);
  X509_STORE* cert_store = SSL_CTX_get_cert_store(ssl_ctx);
  if (cert_store != nullptr) {
    bssl::UniquePtr<STACK_OF(X509_OBJECT)> objs(
        X509_STORE_get1_objects(cert_store));
    if (objs != nullptr) {
      for (const X509_OBJECT* obj : objs.get()) {
        X509* ca = X509_OBJECT_get0_X509(obj);
        if (ca == nullptr) {
          continue;
        }
        uint8_t* der = nullptr;
        const int der_len = i2d_X509(ca, &der);
        if (der_len > 0) {
          CertAddEncodedCertificateToStore(
              store.get(), X509_ASN_ENCODING | PKCS_7_ASN_ENCODING, der,
              static_cast<DWORD>(der_len), CERT_STORE_ADD_ALWAYS, nullptr);
          OPENSSL_free(der);
        }
      }
    }
  }

  return leaf_context;
}

static bool VerifyCertificateChain(PCCERT_CONTEXT cert_context,
                                   bool is_client,
                                   bool cn_fallback) {
  // Require Server Auth (when client) or Client Auth (when server) for every
  // certificate in the path. CERT_CHAIN_POLICY_SSL relies on RequestedUsage to
  // tell server from client certificates, and with an empty RequestedUsage
  // any usage passes, including on certificates whose EKUs Windows restricts
  // through store properties (CERT_ENHKEY_USAGE_PROP_ID, e.g. set by an admin
  // or from the AuthRoot CTL). See the CERT_CHAIN_POLICY_SSL note and the AND
  // semantics in:
  // https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/nf-wincrypt-certverifycertificatechainpolicy#parameters
  // https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/ns-wincrypt-cert_usage_match#remarks
  LPSTR usage_identifier = const_cast<LPSTR>(
      is_client ? szOID_PKIX_KP_SERVER_AUTH : szOID_PKIX_KP_CLIENT_AUTH);

  // Lower the per-retrieval network timeout (e.g. for AIA issuer fetches)
  // from the 15 s default to the 10 s Microsoft recommends for TLS, and enable
  // end-certificate caching (CERT_CHAIN_CACHE_END_CERT) across repeated TLS
  // connections to the same peer. The timeout applies to each URL rather than
  // cumulatively, so it shortens, but does not cap, how long a slow or hostile
  // server can hold a worker. See the TLS recommendations in:
  // https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/nf-wincrypt-certgetcertificatechain#remarks
  constexpr DWORD kUrlRetrievalTimeoutMs = 10 * 1000;
  CERT_CHAIN_PARA chain_para;
  memset(&chain_para, 0, sizeof(chain_para));
  chain_para.cbSize = sizeof(chain_para);
  chain_para.RequestedUsage.dwType = USAGE_MATCH_TYPE_AND;
  chain_para.RequestedUsage.Usage.cUsageIdentifier = 1;
  chain_para.RequestedUsage.Usage.rgpszUsageIdentifier = &usage_identifier;
  chain_para.dwUrlRetrievalTimeout = kUrlRetrievalTimeoutMs;

  PCCERT_CHAIN_CONTEXT raw_chain_context = nullptr;
  if (!CertGetCertificateChain(
          nullptr,  // default chain engine (HCCE_CURRENT_USER)
          cert_context,
          nullptr,                   // current system time
          cert_context->hCertStore,  // search provided intermediate certs
          &chain_para, CERT_CHAIN_CACHE_END_CERT, nullptr,
          &raw_chain_context)) {
    return false;
  }
  ScopedCertChainContext chain_context(raw_chain_context);
  if (chain_context->TrustStatus.dwErrorStatus != CERT_TRUST_NO_ERROR) {
    if (SSL_LOG_STATUS) {
      Syslog::Print("CertGetCertificateChain trust error status: 0x%08lx\n",
                    chain_context->TrustStatus.dwErrorStatus);
    }
    return false;
  }

  if (cn_fallback) {
    // RFC 5280 checks dNSName constraints only against dNSName SAN entries
    // ("If no name of the type is in the certificate, the certificate is
    // acceptable"), so a host name matched via the CN fallback escapes them.
    // Like BoringSSL's check_name_constraints
    // (X509_V_ERR_NAME_CONSTRAINTS_WITHOUT_SANS, see
    // reject_dns_name_in_common_name in
    // third_party/boringssl/src/crypto/x509/x509_vfy.cc), reject such a leaf
    // if any CA in the chain has an X.509 name constraints extension or
    // external Windows root-program name constraints
    // (CERT_ROOT_PROGRAM_NAME_CONSTRAINTS_PROP_ID). See:
    // https://datatracker.ietf.org/doc/html/rfc5280#section-4.2.1.10
    for (DWORD c = 0; c < chain_context->cChain; ++c) {
      const CERT_SIMPLE_CHAIN* simple_chain = chain_context->rgpChain[c];
      for (DWORD e = (c == 0 ? 1 : 0); e < simple_chain->cElement; ++e) {
        const PCCERT_CONTEXT ca_context =
            simple_chain->rgpElement[e]->pCertContext;
        const CERT_INFO* cert_info = ca_context->pCertInfo;
        if (CertFindExtension(szOID_NAME_CONSTRAINTS, cert_info->cExtension,
                              cert_info->rgExtension) != nullptr) {
          return false;
        }
        DWORD prop_len = 0;
        if (CertGetCertificateContextProperty(
                ca_context, CERT_ROOT_PROGRAM_NAME_CONSTRAINTS_PROP_ID, nullptr,
                &prop_len) &&
            prop_len > 0) {
          return false;
        }
      }
    }
  }

  // VerifyHostName already matched the name before the request was posted
  // (cert_context is null otherwise). Leave pwszServerName null and set
  // SECURITY_FLAG_IGNORE_CERT_CN_INVALID (defined in wininet.h, which is not
  // included), as Chromium's CertVerifyProcWin did, so CERT_CHAIN_POLICY_SSL
  // skips its own name matching but applies its other checks. See:
  // https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/ns-wincrypt-httpspolicycallbackdata
  constexpr DWORD kSecurityFlagIgnoreCertCnInvalid = 0x00001000;
  SSL_EXTRA_CERT_CHAIN_POLICY_PARA ssl_policy_para;
  memset(&ssl_policy_para, 0, sizeof(ssl_policy_para));
  ssl_policy_para.cbSize = sizeof(ssl_policy_para);
  ssl_policy_para.dwAuthType = is_client ? AUTHTYPE_SERVER : AUTHTYPE_CLIENT;
  ssl_policy_para.fdwChecks = kSecurityFlagIgnoreCertCnInvalid;

  CERT_CHAIN_POLICY_PARA policy_para;
  memset(&policy_para, 0, sizeof(policy_para));
  policy_para.cbSize = sizeof(policy_para);
  policy_para.pvExtraPolicyPara = &ssl_policy_para;

  CERT_CHAIN_POLICY_STATUS policy_status;
  memset(&policy_status, 0, sizeof(policy_status));
  policy_status.cbSize = sizeof(policy_status);

  // CertVerifyCertificateChainPolicy returns TRUE even when the chain fails the
  // policy check; the policy verdict is stored in `policy_status.dwError`. See:
  // https://learn.microsoft.com/en-us/windows/win32/api/wincrypt/nf-wincrypt-certverifycertificatechainpolicy#return-value
  if (!CertVerifyCertificateChainPolicy(CERT_CHAIN_POLICY_SSL,
                                        chain_context.get(), &policy_para,
                                        &policy_status)) {
    return false;
  }
  if (policy_status.dwError != ERROR_SUCCESS) {
    if (SSL_LOG_STATUS) {
      Syslog::Print("CertVerifyCertificateChainPolicy error: 0x%08lx\n",
                    policy_status.dwError);
    }
    return false;
  }
  return true;
}

class WindowsTrustEvaluateTask : public TrustEvaluateTask {
 public:
  WindowsTrustEvaluateTask(ScopedCertContext cert_context,
                           bool trusted,
                           bool is_client,
                           bool cn_fallback)
      : cert_context_(std::move(cert_context)),
        trusted_(trusted),
        is_client_(is_client),
        cn_fallback_(cn_fallback) {}

  intptr_t ApproximateSize() const override {
    intptr_t size = sizeof(*this);
    if (cert_context_ != nullptr) {
      size += cert_context_->cbCertEncoded;
    }
    return size;
  }

  bool Evaluate() override {
    if (cert_context_ == nullptr) {
      return trusted_;
    }
    return VerifyCertificateChain(cert_context_.get(), is_client_,
                                  cn_fallback_);
  }

 private:
  ScopedCertContext cert_context_;
  const bool trusted_;
  const bool is_client_;
  const bool cn_fallback_;

  DISALLOW_COPY_AND_ASSIGN(WindowsTrustEvaluateTask);
};

std::pair<ssl_verify_result_t, std::unique_ptr<TrustEvaluateTask>>
SSLCertContext::PrepareTrustEvaluate(SSL* ssl,
                                     SSLFilter* filter,
                                     STACK_OF(X509) * chain,
                                     X509* leaf_cert) {
  const bool is_client = filter->is_client();
  const bool trusted = VerifyCustomStore(ssl, leaf_cert, chain, is_client);
  if (trusted && !SSLCertContext::long_ssl_cert_evaluation()) {
    return {ssl_verify_ok, nullptr};
  }

  // If CryptoAPI has nothing to check (trust_builtin() is false, the name does
  // not match, or the leaf does not parse), cert_context stays null and
  // WindowsTrustEvaluateTask::Evaluate just echoes `trusted`. Post anyway:
  // badCertificateCallback is only invoked from the Dart reply handler.
  bool cn_fallback = false;
  ScopedCertContext cert_context;
  if (!trusted && trust_builtin() &&
      VerifyHostName(filter, leaf_cert, &cn_fallback)) {
    cert_context = CreateCertContextWithChain(ssl);
  }

  return {ssl_verify_retry,
          std::make_unique<WindowsTrustEvaluateTask>(
              std::move(cert_context), trusted, is_client, cn_fallback)};
}

#endif  // !defined(DART_TARGET_OS_WINDOWS_UWP)

void SSLCertContext::TrustBuiltinRoots() {
  // First, try to use locations specified on the command line.
  if (root_certs_file() != nullptr) {
    LoadRootCertFile(root_certs_file());
    return;
  }
  if (root_certs_cache() != nullptr) {
    LoadRootCertCache(root_certs_cache());
    return;
  }

  if (bypass_trusting_system_roots()) {
    if (SSL_LOG_STATUS) {
      Syslog::Print("Bypass trusting Windows built-in roots\n");
    }
    return;
  }
#if !defined(DART_TARGET_OS_WINDOWS_UWP)
  if (SSL_LOG_STATUS) {
    Syslog::Print("Trusting Windows built-in roots\n");
  }
  set_trust_builtin(true);
#endif  // !defined(DART_TARGET_OS_WINDOWS_UWP)
}

#if defined(DART_TARGET_OS_WINDOWS_UWP)
void SSLCertContext::RegisterCallbacks(SSL* ssl) {}

TrustEvaluateHandlerFunc SSLCertContext::GetTrustEvaluateHandler() {
  return nullptr;
}
#endif  // defined(DART_TARGET_OS_WINDOWS_UWP)

}  // namespace bin
}  // namespace dart

#endif  // defined(DART_HOST_OS_WINDOWS)

#endif  // !defined(DART_IO_SECURE_SOCKET_DISABLED)
