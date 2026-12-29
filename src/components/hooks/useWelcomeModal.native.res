type control = {isOpen: bool, @as("open") open_: unit => unit, close: unit => unit}
let useWelcomeModal = () => JsExn.throw(JsError.make("useWelcomeModal is web only"))
