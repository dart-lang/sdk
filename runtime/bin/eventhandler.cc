// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "bin/eventhandler.h"

#include "bin/builtin.h"
#include "bin/dart_io_ffi.h"
#include "bin/dartutils.h"
#include "bin/file_system_watcher.h"
#include "bin/lockers.h"
#include "bin/socket.h"
#include "bin/thread.h"

#include "include/dart_api.h"

namespace dart {
namespace bin {

static EventHandler* event_handler = nullptr;
static Monitor* shutdown_monitor = nullptr;

void EventHandler::Start() {
  FileSystemWatcher::InitOnce();

  // Initialize global socket registry.
  ListeningSocketRegistry::Initialize();

  ASSERT(event_handler == nullptr);
  shutdown_monitor = new Monitor();
  event_handler = new EventHandler();
  event_handler->delegate_.Start(event_handler);

  if (!SocketBase::Initialize()) {
    FATAL("Failed to initialize sockets");
  }
}

void EventHandler::NotifyShutdownDone() {
  MonitorLocker ml(shutdown_monitor);
  ml.Notify();
}

void EventHandler::Stop() {
  if (event_handler == nullptr) {
    return;
  }

  // Wait until it has stopped.
  {
    MonitorLocker ml(shutdown_monitor);

    // Signal to event handler that we want it to stop.
    event_handler->delegate_.Shutdown();
    ml.Wait(Monitor::kNoTimeout);
  }

  // Cleanup
  delete event_handler;
  event_handler = nullptr;
  delete shutdown_monitor;
  shutdown_monitor = nullptr;

  // Destroy the global socket registry.
  ListeningSocketRegistry::Cleanup();

  FileSystemWatcher::Cleanup();
}

EventHandlerImplementation* EventHandler::delegate() {
  if (event_handler == nullptr) {
    return nullptr;
  }
  return &event_handler->delegate_;
}

void EventHandler::SendFromNative(intptr_t id, Dart_Port port, int64_t data) {
  event_handler->SendData(id, port, data);
}

extern "C" void DartIo_EventHandler_SendData(Dart_Handle sender,
                                             Dart_Handle port_handle,
                                             Dart_Handle data_handle) {
  // Get the id out of the send port. If the handle is not a send port
  // we will get an error and propagate that out.
  Dart_Port dart_port;
  Dart_Handle result = Dart_SendPortGetId(port_handle, &dart_port);
  if (Dart_IsError(result)) {
    Dart_PropagateError(result);
    UNREACHABLE();
  }
  // TODO(dacoharkes): Migrate `data_handle` to `int64_t` in the signature once
  // 32-bit simulator FFI supports it.
  int64_t data = DartUtils::GetIntegerValue(data_handle);
  intptr_t id;
  if (Dart_IsNull(sender)) {
    id = kTimerId;
  } else {
    Socket* socket = Socket::GetSocketIdNativeField(sender);
    ASSERT(dart_port != ILLEGAL_PORT);
    socket->set_port(dart_port);
    socket->Retain();  // inc refcount before sending to the eventhandler.
    id = reinterpret_cast<intptr_t>(socket);
  }
  event_handler->SendData(id, dart_port, data);
}

// TODO(dacoharkes): Migrate return type to `int64_t` once 32-bit simulator FFI
// supports it.
extern "C" Dart_Handle DartIo_EventHandler_TimerMillisecondClock() {
  return Dart_NewInteger(TimerUtils::GetCurrentMonotonicMillis());
}

}  // namespace bin
}  // namespace dart
