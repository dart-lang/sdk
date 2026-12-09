// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/thread_pool.h"
#include "vm/lockers.h"
#include "vm/os.h"
#include "vm/unit_test.h"

namespace dart {

DECLARE_FLAG(int, worker_timeout_millis);

// Some of these tests change VM flags, so they should run without a full VM
// startup to prevent races on the flag changes. None of the tests require full
// VM startup, so we do this for all of them.
#define THREAD_POOL_UNIT_TEST_CASE(name)                                       \
  static void name##helper();                                                  \
  UNIT_TEST_CASE(name) {                                                       \
    OSThread::Init();                                                          \
    name##helper();                                                            \
    /* Delete the current thread's TLS and set it's TLS to null. */            \
    /* If it is the last thread then the destructor would call */              \
    /* OSThread::Cleanup. */                                                   \
    OSThread* os_thread = OSThread::Current();                                 \
    OSThread::SetCurrent(nullptr);                                             \
    delete os_thread;                                                          \
  }                                                                            \
  void name##helper()

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_Create) {
  ThreadPool thread_pool;
}

class TestTask : public ThreadPool::Task {
 public:
  TestTask(Monitor* sync, bool* done) : sync_(sync), done_(done) {}

  // Before running the task, *done_ should be true. This lets the caller
  // ASSERT things knowing that the thread is still around. To unblock the
  // thread, the caller should take the lock, set *done_ to false, and Notify()
  // the monitor.
  virtual void Run() {
    {
      MonitorLocker ml(sync_);
      while (*done_) {
        ml.Wait();
      }
    }
    MonitorLocker ml(sync_);
    *done_ = true;
    ml.Notify();
  }

 private:
  Monitor* sync_;
  bool* done_;
};

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_RunOne) {
  ThreadPool thread_pool;
  Monitor sync;
  bool done = true;
  thread_pool.Run<TestTask>(&sync, &done);
  {
    MonitorLocker ml(&sync);
    done = false;
    ml.Notify();
    while (!done) {
      ml.Wait();
    }
  }
  EXPECT(done);

  // Do a sanity test on the worker stats.
  EXPECT_EQ(1U, thread_pool.workers_started());
  EXPECT(!thread_pool.has_pending_dead_worker());
}

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_RunMany) {
  const int kTaskCount = 100;
  ThreadPool thread_pool;
  Monitor sync[kTaskCount];
  bool done[kTaskCount];

  for (int i = 0; i < kTaskCount; i++) {
    done[i] = true;
    thread_pool.Run<TestTask>(&sync[i], &done[i]);
  }
  for (int i = 0; i < kTaskCount; i++) {
    MonitorLocker ml(&sync[i]);
    done[i] = false;
    ml.Notify();
    while (!done[i]) {
      ml.Wait();
    }
    EXPECT(done[i]);
  }
}

class SleepTask : public ThreadPool::Task {
 public:
  SleepTask(Monitor* sync, int* started_count, int* slept_count, int millis)
      : sync_(sync),
        started_count_(started_count),
        slept_count_(slept_count),
        millis_(millis) {}

  virtual void Run() {
    {
      MonitorLocker ml(sync_);
      *started_count_ = *started_count_ + 1;
      ml.Notify();
    }
    // Sleep so we can be sure the ThreadPool destructor blocks until we're
    // done.
    OS::Sleep(millis_);
    {
      MonitorLocker ml(sync_);
      *slept_count_ = *slept_count_ + 1;
      // No notification here. The main thread is blocked in ThreadPool
      // shutdown waiting for this thread to finish.
    }
  }

 private:
  Monitor* sync_;
  int* started_count_;
  int* slept_count_;
  int millis_;
};

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_WorkerShutdown) {
  const int kTaskCount = 10;
  Monitor sync;
  int slept_count = 0;
  int started_count = 0;

  // Set up the ThreadPool so that workers notify before they exit.
  ThreadPool* thread_pool = new ThreadPool();

  // Run a single task.
  for (int i = 0; i < kTaskCount; i++) {
    thread_pool->Run<SleepTask>(&sync, &started_count, &slept_count, 2);
  }

  {
    // Wait for everybody to start.
    MonitorLocker ml(&sync);
    while (started_count < kTaskCount) {
      ml.Wait();
    }
  }

  // Kill the thread pool while the workers are sleeping.
  delete thread_pool;
  thread_pool = nullptr;

  int final_count = 0;
  {
    MonitorLocker ml(&sync);
    final_count = slept_count;
  }

  // We should have waited for all the workers to finish, so they all should
  // have had a chance to increment slept_count.
  EXPECT_EQ(kTaskCount, final_count);
}

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_WorkerTimeout) {
  // Adjust the worker timeout so that we timeout quickly.
  int saved_timeout = FLAG_worker_timeout_millis;
  FLAG_worker_timeout_millis = 1;

  {
    ThreadPool thread_pool;
    EXPECT_EQ(0U, thread_pool.workers_started());
    EXPECT(!thread_pool.has_pending_dead_worker());

    // Run a worker.
    Monitor sync;
    bool done = true;
    thread_pool.Run<TestTask>(&sync, &done);
    EXPECT_EQ(1U, thread_pool.workers_started());
    EXPECT(!thread_pool.has_pending_dead_worker());

    {
      MonitorLocker ml(&sync);
      done = false;
      ml.Notify();
      while (!done) {
        ml.Wait();
      }
    }
    EXPECT(done);

    // Wait up to 5 seconds to see if a worker times out.
    const int kMaxWait = 5000;
    int waited = 0;
    while (!thread_pool.has_pending_dead_worker() && waited < kMaxWait) {
      OS::Sleep(1);
      waited += 1;
    }
    EXPECT(thread_pool.has_pending_dead_worker());
  }

  FLAG_worker_timeout_millis = saved_timeout;
}

#if defined(DART_HOST_OS_WINDOWS)
class PendingIOTask : public ThreadPool::Task {
 public:
  PendingIOTask(HANDLE pipe,
                OVERLAPPED* overlapped,
                char* buffer,
                DWORD buffer_size,
                Monitor* sync,
                bool* started)
      : pipe_(pipe),
        overlapped_(overlapped),
        buffer_(buffer),
        buffer_size_(buffer_size),
        sync_(sync),
        started_(started) {}

  virtual void Run() {
    BOOL ok = ReadFile(pipe_, buffer_, buffer_size_, nullptr, overlapped_);
    EXPECT(!ok);
    EXPECT_EQ(static_cast<DWORD>(ERROR_IO_PENDING), GetLastError());

    BOOL io_pending = FALSE;
    EXPECT(GetThreadIOPendingFlag(GetCurrentThread(), &io_pending));
    EXPECT(io_pending != FALSE);

    MonitorLocker ml(sync_);
    *started_ = true;
    ml.Notify();
  }

 private:
  HANDLE pipe_;
  OVERLAPPED* overlapped_;
  char* buffer_;
  DWORD buffer_size_;
  Monitor* sync_;
  bool* started_;
};

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_WorkerTimeoutWithPendingIO) {
  int saved_timeout = FLAG_worker_timeout_millis;
  FLAG_worker_timeout_millis = 1;

  wchar_t pipe_name[128];
  swprintf(pipe_name, ARRAY_SIZE(pipe_name),
           L"\\\\.\\pipe\\dart_thread_pool_test_%lu_%llu",
           GetCurrentProcessId(),
           static_cast<uint64_t>(OS::GetCurrentMonotonicMicros()));

  HANDLE server_pipe =
      CreateNamedPipeW(pipe_name, PIPE_ACCESS_DUPLEX | FILE_FLAG_OVERLAPPED,
                       PIPE_TYPE_BYTE | PIPE_READMODE_BYTE | PIPE_WAIT, 1, 4096,
                       4096, 0, nullptr);
  EXPECT(server_pipe != INVALID_HANDLE_VALUE);

  HANDLE client_pipe =
      CreateFileW(pipe_name, GENERIC_READ | GENERIC_WRITE, 0, nullptr,
                  OPEN_EXISTING, FILE_FLAG_OVERLAPPED, nullptr);
  EXPECT(client_pipe != INVALID_HANDLE_VALUE);

  OVERLAPPED overlapped = {};
  overlapped.hEvent = CreateEventW(nullptr, TRUE, FALSE, nullptr);
  EXPECT(overlapped.hEvent != nullptr);
  char read_buf[16] = {};

  {
    ThreadPool thread_pool;
    Monitor sync;
    bool started = false;
    thread_pool.Run<PendingIOTask>(server_pipe, &overlapped, read_buf,
                                   sizeof(read_buf), &sync, &started);
    {
      MonitorLocker ml(&sync);
      while (!started) {
        ml.Wait();
      }
    }

    // Sleep well past worker_timeout_millis: the worker must stay alive while
    // its pending I/O has not completed.
    OS::Sleep(100);
    EXPECT_EQ(1U, thread_pool.workers_started());
    EXPECT(!thread_pool.has_pending_dead_worker());
    EXPECT_EQ(static_cast<DWORD>(WAIT_TIMEOUT),
              WaitForSingleObject(overlapped.hEvent, 0));

    // Complete the pending read from the client end.
    const char kPayload[] = "ok";
    DWORD written = 0;
    OVERLAPPED write_ov = {};
    write_ov.hEvent = CreateEventW(nullptr, TRUE, FALSE, nullptr);
    EXPECT(write_ov.hEvent != nullptr);
    BOOL write_ok = WriteFile(client_pipe, kPayload, 2, &written, &write_ov);
    if (!write_ok) {
      EXPECT_EQ(static_cast<DWORD>(ERROR_IO_PENDING), GetLastError());
      EXPECT(GetOverlappedResult(client_pipe, &write_ov, &written, TRUE));
    }
    EXPECT_EQ(static_cast<DWORD>(2), written);
    CloseHandle(write_ov.hEvent);

    EXPECT_EQ(static_cast<DWORD>(WAIT_OBJECT_0),
              WaitForSingleObject(overlapped.hEvent, 5000));
    DWORD read_bytes = 0;
    EXPECT(GetOverlappedResult(server_pipe, &overlapped, &read_bytes, FALSE));
    EXPECT_EQ(static_cast<DWORD>(2), read_bytes);

    // Once the I/O completes, the idle worker should time out and exit.
    const int kMaxWait = 5000;
    int waited = 0;
    while (!thread_pool.has_pending_dead_worker() && waited < kMaxWait) {
      OS::Sleep(1);
      waited += 1;
    }
    EXPECT(thread_pool.has_pending_dead_worker());
  }

  CloseHandle(overlapped.hEvent);
  CloseHandle(client_pipe);
  CloseHandle(server_pipe);
  FLAG_worker_timeout_millis = saved_timeout;
}
#endif  // defined(DART_HOST_OS_WINDOWS)

class SpawnTask : public ThreadPool::Task {
 public:
  SpawnTask(ThreadPool* pool, Monitor* sync, int todo, int total, int* done)
      : pool_(pool), sync_(sync), todo_(todo), total_(total), done_(done) {}

  virtual void Run() {
    todo_--;  // Subtract one for current task.
    int child_todo = todo_ / 2;

    // Spawn 0-2 children.
    if (todo_ > 0) {
      pool_->Run<SpawnTask>(pool_, sync_, todo_ - child_todo, total_, done_);
    }
    if (todo_ > 1) {
      pool_->Run<SpawnTask>(pool_, sync_, child_todo, total_, done_);
    }

    {
      MonitorLocker ml(sync_);
      (*done_)++;
      if (*done_ >= total_) {
        ml.Notify();
      }
    }
  }

 private:
  ThreadPool* pool_;
  Monitor* sync_;
  int todo_;
  int total_;
  int* done_;
};

THREAD_POOL_UNIT_TEST_CASE(ThreadPool_RecursiveSpawn) {
  ThreadPool thread_pool;
  Monitor sync;
  const int kTotalTasks = 500;
  int done = 0;
  thread_pool.Run<SpawnTask>(&thread_pool, &sync, kTotalTasks, kTotalTasks,
                             &done);
  {
    MonitorLocker ml(&sync);
    while (done < kTotalTasks) {
      ml.Wait();
    }
  }
  EXPECT_EQ(kTotalTasks, done);
}

}  // namespace dart
