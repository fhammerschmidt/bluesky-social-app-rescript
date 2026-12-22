type tldts
type parsed = {isIcann: Nullable.t<bool>}
@send external parse: (tldts, string) => parsed = "parse"

let commonErrorPattern = /([a-zA-Z0-9._%+-]+)@(gnail\.(co|com)|gmaill\.(co|com)|gmai\.(co|com)|gmail\.co|gmal\.(co|com)|iclod\.(co|com)|icloud\.co|outllok\.(co|com)|outlok\.(co|com)|outlook\.co|yaoo\.(co|com)|yaho\.(co|com)|yahoo\.co|yahooo\.(co|com))$/

let isEmailMaybeInvalid = (email, dynamicTldts) => {
  let isIcann = parse(dynamicTldts, email).isIcann
  switch isIcann {
  | Value(true) => commonErrorPattern->RegExp.test(email)
  | Value(false) | Null | Undefined => true
  }
}
