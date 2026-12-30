type controller
type signal
@new external make: unit => controller = "AbortController"
@get external signal: controller => signal = "signal"
@send external abort: controller => unit = "abort"

type eventOptions = {once: bool}

@send
external addEventListener: (signal, string, unit => unit, eventOptions) => unit = "addEventListener"

@send external removeEventListener: (signal, string, unit => unit) => unit = "removeEventListener"

@get external aborted: signal => bool = "aborted"

@send external addEventListenerDefault: (signal, string, unit => unit) => unit = "addEventListener"
