// Native production Babel uses Object.assign and its rest helper; web retains
// native object spread. These are genuine open RN props, including extra keys.
let omit = (props, excluded) =>
  AppEnv.isWeb
    ? JsObject.omitOwnEnumerable(props, excluded)
    : JsObject.omitBabelRest(props, excluded)

let merge = (first, rest, overrides) => {
  if AppEnv.isWeb {
    JsObject.copyOwnEnumerableTo(first, rest)
    JsObject.copyOwnEnumerableTo(first, overrides)
    first
  } else {
    JsObject.assignTwo(first, rest, overrides)
  }
}
