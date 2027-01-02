// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new external unsupported: unit => JsError.t = "NotImplementedError"

let updateActiveViewAsync = async () => JsExn.throw(unsupported())

@react.componentWithProps
let make = ({children}: SwissArmyTypes.visibilityProps) => children

let default = make
