module JsObject = Bindings.JsObject
module JsValue = Bindings.JsValue
type accountPreview = {handle: option<string>, profile: unknown}
type state = [#none | #suspended | #takendown]
type accountEnforcement = {state: state, expiresAt: option<string>}
// After the native typeof guard, read the same property again as the original.
// This also retains its observable behavior for accessors and proxies.
@get_index external boolProperty: (unknown, string) => bool = ""
@get_index external stringProperty: (unknown, string) => string = ""
@get_index external stateProperty: (unknown, string) => state = ""
let isObject = data => JsValue.isTruthy(data) && typeof(data) == #object

let getHasActiveStrikes = data => {
  if (
    isObject(data) &&
    JsObject.hasProperty(data, "hasActiveStrikes") &&
    typeof(JsObject.get(data, "hasActiveStrikes")) == #boolean
  ) {
    Some(boolProperty(data, "hasActiveStrikes"))
  } else {
    None
  }
}

let getAccountPreview = data => {
  if !isObject(data) || !JsObject.hasProperty(data, "account") {
    None
  } else {
    let account = JsObject.get(data, "account")
    if !isObject(account) {
      None
    } else {
      Some({
        handle: JsObject.hasProperty(account, "handle") &&
        typeof(JsObject.get(account, "handle")) == #string
          ? Some(stringProperty(account, "handle"))
          : None,
        profile: JsObject.hasProperty(account, "profile")
          ? JsObject.get(account, "profile")
          : JsValue.toUnknown(None),
      })
    }
  }
}

let getAccountEnforcement = data => {
  if !isObject(data) || !JsObject.hasProperty(data, "enforcement") {
    None
  } else {
    let value = JsObject.get(data, "enforcement")
    if !isObject(value) || !JsObject.hasProperty(value, "state") {
      None
    } else if (
      stringProperty(value, "state") != "none" &&
      stringProperty(value, "state") != "suspended" &&
      stringProperty(value, "state") != "takendown"
    ) {
      None
    } else {
      let expiresAt =
        JsObject.hasProperty(value, "expiresAt") &&
        typeof(JsObject.get(value, "expiresAt")) == #string &&
        JsValue.isFiniteNumber(Bindings.JsDate.parse(stringProperty(value, "expiresAt")))
          ? Some(stringProperty(value, "expiresAt"))
          : None
      Some({state: stateProperty(value, "state"), expiresAt})
    }
  }
}
