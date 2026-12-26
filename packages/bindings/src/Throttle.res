// A throttled effect is the original callable lodash object; cancellation
// must use that object's own receiver.
type t = unit => unit
type options = {leading: bool, trailing: bool}
@module("lodash.throttle") external make: (t, float, options) => t = "default"
@send external cancel: t => unit = "cancel"
