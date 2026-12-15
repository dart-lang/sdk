// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// This is a utility program for testing that the Dart binary correctly handles
// custom stdio handle setups on Windows:
//   - default (or --same-stdout-stderr): stdout and stderr are the same handle
//     (e.g., GitBash / https://github.com/dart-lang/sdk/issues/61981).
//   - --overlapped-stdin: stdin is a named pipe opened with
//     FILE_FLAG_OVERLAPPED, forwarded from this helper's stdin
//     (https://github.com/dart-lang/sdk/issues/65207).

#include "platform/globals.h"
#if defined(DART_HOST_OS_WINDOWS)

#include <cstdio>
#include <cstring>
#include <source_location>
#include <string>
#include <vector>

struct StdioHandles {
  HANDLE in;
  HANDLE out;
  HANDLE err;
};

struct StdinPumpArgs {
  HANDLE src;
  HANDLE dst;
};

static void ReportErrorAndAbort(
    std::source_location location = std::source_location::current()) {
  const auto code = GetLastError();

  wchar_t buffer[512];
  auto message_size =
      FormatMessageW(FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS,
                     nullptr, code, MAKELANGID(LANG_NEUTRAL, SUBLANG_DEFAULT),
                     buffer, ARRAY_SIZE(buffer), nullptr);
  if (message_size == 0) {
    _snwprintf(buffer, ARRAY_SIZE(buffer), L"OS Error %lu", code);
  }
  fprintf(stderr, "error at %s:%d: %ls\n", location.file_name(),
          location.line(), buffer);
  abort();
}

static void AppendQuotedArg(std::wstring* out, const char* arg) {
  std::wstring warg;
  int len = MultiByteToWideChar(CP_ACP, 0, arg, -1, nullptr, 0);
  if (len > 1) {
    warg.resize(len);
    MultiByteToWideChar(CP_ACP, 0, arg, -1, warg.data(), len);
    warg.pop_back();
  }
  const bool needs_quotes =
      warg.empty() || warg.find_first_of(L" \t\"") != std::wstring::npos;
  if (!needs_quotes) {
    *out += warg;
    return;
  }
  out->push_back(L'"');
  size_t backslashes = 0;
  for (wchar_t ch : warg) {
    if (ch == L'\\') {
      backslashes++;
    } else if (ch == L'"') {
      out->append(backslashes * 2 + 1, L'\\');
      out->push_back(L'"');
      backslashes = 0;
    } else {
      out->append(backslashes, L'\\');
      backslashes = 0;
      out->push_back(ch);
    }
  }
  out->append(backslashes * 2, L'\\');
  out->push_back(L'"');
}

static DWORD WINAPI PumpStdinThread(LPVOID param) {
  auto* args = reinterpret_cast<StdinPumpArgs*>(param);
  char buffer[4096];
  DWORD bytes_read = 0;
  while (ReadFile(args->src, buffer, sizeof(buffer), &bytes_read, nullptr) &&
         bytes_read > 0) {
    DWORD total_written = 0;
    while (total_written < bytes_read) {
      DWORD bytes_written = 0;
      if (!WriteFile(args->dst, buffer + total_written,
                     bytes_read - total_written, &bytes_written, nullptr)) {
        return 0;
      }
      total_written += bytes_written;
    }
  }
  CloseHandle(args->dst);
  return 0;
}

static void CreateOverlappedStdinPipe(HANDLE* pipe_read, HANDLE* pipe_write) {
  wchar_t pipe_name[128];
  // To work under app containers, must use the prefix `\\.\pipe\LOCAL\`.
  _snwprintf(pipe_name, ARRAY_SIZE(pipe_name),
             L"\\\\.\\pipe\\LOCAL\\dart_create_process_test_helper_%lu",
             GetCurrentProcessId());

  *pipe_write = CreateNamedPipeW(
      pipe_name, PIPE_ACCESS_OUTBOUND | FILE_FLAG_FIRST_PIPE_INSTANCE,
      PIPE_TYPE_BYTE | PIPE_WAIT,
      /*nMaxInstances=*/1,
      /*nOutBufferSize=*/4096,
      /*nInBufferSize=*/4096,
      /*nDefaultTimeOut=*/0,
      /*lpSecurityAttributes=*/nullptr);
  if (*pipe_write == INVALID_HANDLE_VALUE) {
    ReportErrorAndAbort();
  }

  SECURITY_ATTRIBUTES inherit_sa;
  ZeroMemory(&inherit_sa, sizeof(inherit_sa));
  inherit_sa.nLength = sizeof(inherit_sa);
  inherit_sa.bInheritHandle = TRUE;

  *pipe_read =
      CreateFileW(pipe_name, GENERIC_READ, /*dwShareMode=*/0, &inherit_sa,
                  OPEN_EXISTING, FILE_READ_ATTRIBUTES | FILE_FLAG_OVERLAPPED,
                  /*hTemplateFile=*/nullptr);
  if (*pipe_read == INVALID_HANDLE_VALUE) {
    ReportErrorAndAbort();
  }
}

static DWORD LaunchProcessWith(
    wchar_t* command_line,
    const StdioHandles& stdio_handles,
    bool log_launch,
    HANDLE child_only_handle = INVALID_HANDLE_VALUE) {
  if (log_launch) {
    fprintf(stderr, "LAUNCHING %ls\n", command_line);
  }

  // Attach child to a kill-on-close job so terminating this helper on timeout
  // also cleans up the child process.
  HANDLE job = CreateJobObjectW(nullptr, nullptr);
  if (job == nullptr) {
    ReportErrorAndAbort();
  }
  JOBOBJECT_EXTENDED_LIMIT_INFORMATION extended_info;
  ZeroMemory(&extended_info, sizeof(extended_info));
  extended_info.BasicLimitInformation.LimitFlags =
      JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
  if (!SetInformationJobObject(job, JobObjectExtendedLimitInformation,
                               &extended_info, sizeof(extended_info))) {
    ReportErrorAndAbort();
  }

  // Setup info
  STARTUPINFOEXW startup_info;
  ZeroMemory(&startup_info, sizeof(startup_info));
  startup_info.StartupInfo.cb = sizeof(startup_info);

  // Setup the handles to inherit. We only want to inherit the three
  // handles for stdin, stdout and stderr.
  startup_info.StartupInfo.hStdInput = stdio_handles.in;
  startup_info.StartupInfo.hStdOutput = stdio_handles.out;
  startup_info.StartupInfo.hStdError = stdio_handles.err;
  startup_info.StartupInfo.dwFlags = STARTF_USESTDHANDLES;

  const DWORD kNumAttributes = 2;
  SIZE_T size = 0;
  // The call to determine the size of an attribute list always fails with
  // ERROR_INSUFFICIENT_BUFFER and that error should be ignored.
  if (!InitializeProcThreadAttributeList(nullptr, kNumAttributes, 0, &size) &&
      (GetLastError() != ERROR_INSUFFICIENT_BUFFER)) {
    ReportErrorAndAbort();
  }
  auto attribute_list =
      reinterpret_cast<LPPROC_THREAD_ATTRIBUTE_LIST>(malloc(size));
  ZeroMemory(attribute_list, size);
  if (!InitializeProcThreadAttributeList(attribute_list, kNumAttributes, 0,
                                         &size)) {
    ReportErrorAndAbort();
  }
  if (!UpdateProcThreadAttribute(attribute_list, 0,
                                 PROC_THREAD_ATTRIBUTE_JOB_LIST, &job,
                                 sizeof(job), nullptr, nullptr)) {
    ReportErrorAndAbort();
  }
  std::vector<HANDLE> inherited_handles;
  auto add_handle = [&inherited_handles](HANDLE h) {
    if (h == nullptr || h == INVALID_HANDLE_VALUE) {
      return;
    }
    for (HANDLE existing : inherited_handles) {
      if (existing == h) {
        return;
      }
    }
    inherited_handles.push_back(h);
  };
  add_handle(stdio_handles.in);
  add_handle(stdio_handles.out);
  add_handle(stdio_handles.err);
  if (!UpdateProcThreadAttribute(
          attribute_list, 0, PROC_THREAD_ATTRIBUTE_HANDLE_LIST,
          inherited_handles.data(), inherited_handles.size() * sizeof(HANDLE),
          nullptr, nullptr)) {
    ReportErrorAndAbort();
  }
  startup_info.lpAttributeList = attribute_list;

  PROCESS_INFORMATION process_info;
  ZeroMemory(&process_info, sizeof(process_info));

  // Create process.
  BOOL result = CreateProcessW(
      /*lpApplicationName=*/nullptr, command_line,
      /*lpProcessAttributes=*/nullptr,
      /*lpThreadAttributes=*/nullptr,
      /*bInheritHandles=*/TRUE,
      /*dwCreationFlags=*/EXTENDED_STARTUPINFO_PRESENT,
      /*lpEnvironment=*/nullptr,
      /*lpCurrentDirectory=*/nullptr,
      reinterpret_cast<STARTUPINFOW*>(&startup_info), &process_info);

  DeleteProcThreadAttributeList(attribute_list);
  free(attribute_list);

  if (result == 0) {
    ReportErrorAndAbort();
  }

  // Close the child's end in the helper so only the child owns it.
  if (child_only_handle != INVALID_HANDLE_VALUE) {
    CloseHandle(child_only_handle);
  }

  if (WaitForSingleObject(process_info.hProcess, INFINITE) != WAIT_OBJECT_0) {
    ReportErrorAndAbort();
  }
  DWORD exit_code = 0;
  if (!GetExitCodeProcess(process_info.hProcess, &exit_code)) {
    ReportErrorAndAbort();
  }
  CloseHandle(process_info.hProcess);
  CloseHandle(process_info.hThread);
  CloseHandle(job);
  return exit_code;
}

int main(int argc, char* argv[]) {
  bool overlapped_stdin = false;
  bool same_stdout_stderr = false;
  int argi = 1;
  while (argi < argc) {
    if (strcmp(argv[argi], "--overlapped-stdin") == 0) {
      overlapped_stdin = true;
      argi++;
    } else if (strcmp(argv[argi], "--same-stdout-stderr") == 0) {
      same_stdout_stderr = true;
      argi++;
    } else if (strcmp(argv[argi], "--") == 0) {
      argi++;
      break;
    } else {
      break;
    }
  }

  if (argi >= argc) {
    fprintf(stderr,
            "Usage: %s [--overlapped-stdin] [--same-stdout-stderr] [--] "
            "<executable> <arg0> ... <argN>\n",
            argv[0]);
    return -1;
  }

  if (!overlapped_stdin) {
    // Preserve default behavior for existing callers (stdout == stderr).
    same_stdout_stderr = true;
  }

  std::wstring command_line;
  for (int i = argi; i < argc; i++) {
    if (i > argi) {
      command_line.push_back(L' ');
    }
    AppendQuotedArg(&command_line, argv[i]);
  }

  HANDLE stdin_handle = GetStdHandle(STD_INPUT_HANDLE);
  HANDLE stdout_handle = GetStdHandle(STD_OUTPUT_HANDLE);
  HANDLE stderr_handle =
      same_stdout_stderr ? stdout_handle : GetStdHandle(STD_ERROR_HANDLE);

  if (overlapped_stdin) {
    HANDLE pipe_read = INVALID_HANDLE_VALUE;
    HANDLE pipe_write = INVALID_HANDLE_VALUE;
    CreateOverlappedStdinPipe(&pipe_read, &pipe_write);

    StdinPumpArgs pump_args = {.src = stdin_handle, .dst = pipe_write};
    HANDLE pump_thread =
        CreateThread(nullptr, 0, PumpStdinThread, &pump_args, 0, nullptr);
    if (pump_thread == nullptr) {
      ReportErrorAndAbort();
    }

    DWORD exit_code = LaunchProcessWith(
        command_line.data(),
        {.in = pipe_read, .out = stdout_handle, .err = stderr_handle},
        /*log_launch=*/false,
        /*child_only_handle=*/pipe_read);
    fflush(stdout);
    fflush(stderr);
    // Terminate directly so a blocked PumpStdinThread does not outlive
    // pump_args on the stack or double-close pipe_write.
    ExitProcess(exit_code);
  }

  DWORD exit_code = LaunchProcessWith(
      command_line.data(),
      {.in = stdin_handle, .out = stdout_handle, .err = stderr_handle},
      /*log_launch=*/true);
  return static_cast<int>(exit_code);
}

#else

int main() {
  return -1;
}

#endif  // defined(DART_HOST_OS_WINDOWS)
