@module("./AbortError") @instanceOf("AbortError") type abortError = private JsError.t
let \"AbortError": JsObject.constructor<unit, abortError>
let cancelable: ('args => promise<'value>, Abort.signal) => 'args => promise<'value>
