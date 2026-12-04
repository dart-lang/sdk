// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#if !defined(DART_IO_SECURE_SOCKET_DISABLED)

#include "platform/globals.h"
#if defined(DART_HOST_OS_MACOS)

#include "bin/security_context.h"

#include <CoreFoundation/CoreFoundation.h>
#include <Security/SecureTransport.h>
#include <Security/Security.h>

#include <openssl/ssl.h>
#include <openssl/x509.h>

#include "bin/secure_socket_filter.h"

namespace dart {
namespace bin {

const intptr_t SSLCertContext::kApproximateSize = sizeof(SSLCertContext);

template <typename T>
class ScopedCFType {
 public:
  explicit ScopedCFType(T obj) : obj_(obj) {}

  ~ScopedCFType() {
    if (obj_ != nullptr) {
      CFRelease(obj_);
    }
  }

  T get() { return obj_; }
  T* ptr() { return &obj_; }
  const T get() const { return obj_; }

  DART_WARN_UNUSED_RESULT T release() {
    T temp = obj_;
    obj_ = nullptr;
    return temp;
  }

  void set(T obj) { obj_ = obj; }

  bool operator==(T other) { return other == get(); }

  bool operator!=(T other) { return other != get(); }

 private:
  T obj_;

  DISALLOW_ALLOCATION();
  DISALLOW_COPY_AND_ASSIGN(ScopedCFType);
};

static void releaseObjects(const void* val, void* context) {
  CFRelease(val);
}

template <>
ScopedCFType<CFMutableArrayRef>::~ScopedCFType() {
  if (obj_ != nullptr) {
    CFIndex count = 0;
    CFArrayApplyFunction(obj_, CFRangeMake(0, CFArrayGetCount(obj_)),
                         releaseObjects, &count);
    CFRelease(obj_);
  }
}

typedef ScopedCFType<CFMutableArrayRef> ScopedCFMutableArrayRef;
typedef ScopedCFType<CFDataRef> ScopedCFDataRef;
typedef ScopedCFType<CFStringRef> ScopedCFStringRef;
typedef ScopedCFType<SecPolicyRef> ScopedSecPolicyRef;
typedef ScopedCFType<SecCertificateRef> ScopedSecCertificateRef;
typedef ScopedCFType<SecTrustRef> ScopedSecTrustRef;

static SecCertificateRef CreateSecCertificateFromX509(X509* cert) {
  if (cert == nullptr) {
    return nullptr;
  }
  int length = i2d_X509(cert, nullptr);
  if (length < 0) {
    return nullptr;
  }
  auto deb_cert = std::make_unique<unsigned char[]>(length);
  unsigned char* temp = deb_cert.get();
  if (i2d_X509(cert, &temp) != length) {
    return nullptr;
  }
  // TODO(bkonyi): we create a copy of the deb_cert here since it's unclear
  // whether or not SecCertificateCreateWithData takes ownership of the CFData.
  // Implementation here:
  // https://opensource.apple.com/source/libsecurity_keychain/libsecurity_keychain-55050.2/lib/SecCertificate.cpp.auto.html
  ScopedCFDataRef cert_buf(CFDataCreate(nullptr, deb_cert.get(), length));
  return SecCertificateCreateWithData(nullptr, cert_buf.get());
}

class MacOSTrustEvaluateTask : public TrustEvaluateTask {
 public:
  MacOSTrustEvaluateTask(SecTrustRef trust,
                         CFMutableArrayRef cert_chain,
                         CFMutableArrayRef trusted_certs)
      : trust_(trust), cert_chain_(cert_chain), trusted_certs_(trusted_certs) {}

  intptr_t ApproximateSize() const override { return sizeof(*this); }

  bool Evaluate() override {
    SecTrustResultType trust_result;
    OSStatus status = SecTrustGetTrustResult(trust_.get(), &trust_result);
    return status == noErr && (trust_result == kSecTrustResultProceed ||
                               trust_result == kSecTrustResultUnspecified);
  }

 private:
  ScopedSecTrustRef trust_;
  ScopedCFMutableArrayRef cert_chain_;
  ScopedCFMutableArrayRef trusted_certs_;

  DISALLOW_COPY_AND_ASSIGN(MacOSTrustEvaluateTask);
};

std::pair<ssl_verify_result_t, std::unique_ptr<TrustEvaluateTask>>
SSLCertContext::PrepareTrustEvaluate(SSL* ssl,
                                     SSLFilter* filter,
                                     STACK_OF(X509) * chain,
                                     X509* leaf_cert) {
  const intptr_t chain_length = sk_X509_num(chain);

  // Convert BoringSSL formatted certificates to SecCertificate certificates.
  ScopedCFMutableArrayRef cert_chain(
      CFArrayCreateMutable(nullptr, chain_length, nullptr));
  for (intptr_t i = 0; i < chain_length; i++) {
    auto cert = sk_X509_value(chain, i);
    ScopedSecCertificateRef sec_cert(CreateSecCertificateFromX509(cert));
    if (sec_cert == nullptr) {
      return {ssl_verify_invalid, nullptr};
    }
    CFArrayAppendValue(cert_chain.get(), sec_cert.release());
  }

  SSL_CTX* ssl_ctx = SSL_get_SSL_CTX(ssl);
  X509_STORE* store = SSL_CTX_get_cert_store(ssl_ctx);
  // Convert all trusted certificates provided by the user via
  // setTrustedCertificatesBytes or the command line into SecCertificates.
  ScopedCFMutableArrayRef trusted_certs(
      CFArrayCreateMutable(nullptr, 0, nullptr));
  ASSERT(store != nullptr);

  bssl::UniquePtr<STACK_OF(X509_OBJECT)> objs(X509_STORE_get1_objects(store));
  if (objs != nullptr) {
    for (const X509_OBJECT* obj : objs.get()) {
      X509* ca = X509_OBJECT_get0_X509(obj);
      if (ca == nullptr) {
        continue;
      }
      ScopedSecCertificateRef cert(CreateSecCertificateFromX509(ca));
      if (cert == nullptr) {
        return {ssl_verify_invalid, nullptr};
      }
      CFArrayAppendValue(trusted_certs.get(), cert.release());
    }
  }

  // Generate a policy for validating chains for SSL.
  CFStringRef cfhostname = nullptr;
  if (filter->hostname() != nullptr) {
    cfhostname = CFStringCreateWithCString(nullptr, filter->hostname(),
                                           kCFStringEncodingUTF8);
  }
  ScopedCFStringRef hostname(cfhostname);
  ScopedSecPolicyRef policy(
      SecPolicyCreateSSL(filter->is_client(), hostname.get()));

  // Create the trust object with the certificates provided by the user.
  ScopedSecTrustRef trust(nullptr);
  OSStatus status = SecTrustCreateWithCertificates(cert_chain.get(),
                                                   policy.get(), trust.ptr());
  if (status != noErr) {
    return {ssl_verify_invalid, nullptr};
  }

  // Add CA certificates provided by the user (or empty array if none provided).
  status = SecTrustSetAnchorCertificates(trust.get(), trusted_certs.get());
  if (status != noErr) {
    return {ssl_verify_invalid, nullptr};
  }

  // Specify whether or not to use the built-in CA certificates for
  // verification.
  status = SecTrustSetAnchorCertificatesOnly(trust.get(), !trust_builtin());
  if (status != noErr) {
    return {ssl_verify_invalid, nullptr};
  }

  return {ssl_verify_retry,
          std::make_unique<MacOSTrustEvaluateTask>(
              trust.release(), cert_chain.release(), trusted_certs.release())};
}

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
  set_trust_builtin(true);
}

}  // namespace bin
}  // namespace dart

#endif  // defined(DART_HOST_OS_MACOS)

#endif  // !defined(DART_IO_SECURE_SOCKET_DISABLED)
