// SDK objects are open: retain extra fields when updating the cache. Native
// Babel uses Object.assign; web evaluates spread sources before overrides.
external fromCopiedFields: dict<unknown> => 'a = "%identity"

let copyUpdate = (source: 'a, override): 'a => {
  if AppEnv.isWeb {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, source)
    JsObject.copyOwnEnumerableTo(target, override())
    fromCopiedFields(target)
  } else {
    JsObject.copyWithOverrides(source, override())
  }
}
