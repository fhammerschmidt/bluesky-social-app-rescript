type controller
type signal
@new external make: unit => controller = "AbortController"
@get external signal: controller => signal = "signal"
@send external abort: controller => unit = "abort"
