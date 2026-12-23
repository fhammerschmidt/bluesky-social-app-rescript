type t
@module("eventemitter3") @new external make: unit => t = "EventEmitter"
@send external addListener: (t, string, 'payload => unit) => t = "addListener"
@send external removeListener: (t, string, 'payload => unit) => t = "removeListener"
@send external emit: (t, string, 'payload) => bool = "emit"
@send external emitEmpty: (t, string) => bool = "emit"
