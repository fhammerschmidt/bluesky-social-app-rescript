type t
@module("eventemitter3") @new external make: unit => t = "EventEmitter"
@send external addListener: (t, string, 'payload => 'result) => t = "addListener"
@send external removeListener: (t, string, 'payload => 'result) => t = "removeListener"
@send external emit: (t, string, 'payload) => bool = "emit"
@send external emitEmpty: (t, string) => bool = "emit"

@send external off: (t, string, unit => unit) => unit = "off"

@send external on: (t, string, 'payload => unit) => t = "on"
@send external offPayload: (t, string, 'payload => unit) => t = "off"

@send external onceEmpty: (t, string, unit => unit) => t = "once"
