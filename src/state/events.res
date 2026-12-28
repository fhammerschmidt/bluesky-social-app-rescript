let emitter = EventEmitter3.make()
let emit = name => EventEmitter3.emitEmpty(emitter, name)->ignore

let listen = (name, fn) => {
  EventEmitter3.addListener(emitter, name, fn)->ignore
  () => EventEmitter3.off(emitter, name, fn)
}

// A soft reset depends on the active screen (usually scrolling and refreshing).
let emitSoftReset = () => emit("soft-reset")
let listenSoftReset = fn => listen("soft-reset", fn)

// A non-chat notification opened the app.
let emitPushNotificationOpened = () => emit("push-notification-opened")
let listenPushNotificationOpened = fn => listen("push-notification-opened", fn)
let emitSessionDropped = () => emit("session-dropped")
let listenSessionDropped = fn => listen("session-dropped", fn)
let emitNetworkConfirmed = () => emit("network-confirmed")
let listenNetworkConfirmed = fn => listen("network-confirmed", fn)
let emitNetworkLost = () => emit("network-lost")
let listenNetworkLost = fn => listen("network-lost", fn)
let emitPostCreated = () => emit("post-created")
let listenPostCreated = fn => listen("post-created", fn)
let emitFocusSearch = () => emit("focus-search")
let listenFocusSearch = fn => listen("focus-search", fn)
