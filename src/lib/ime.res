module V = Bindings.JsValue
@val @scope("Reflect") external has: (unknown, string) => bool = "has"
@get external isComposing: unknown => unknown = "isComposing"
@get external keyCode: unknown => unknown = "keyCode"

/** Safari may fire the confirming keydown after compositionend. */
let isIMEComposing = event =>
  (has(event, "isComposing") && isComposing(event) === V.toUnknown(true)) ||
    (has(event, "keyCode") && keyCode(event) === V.toUnknown(229))
