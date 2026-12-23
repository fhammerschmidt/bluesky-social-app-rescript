module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

// Regex from the Go implementation:
// https://github.com/bluesky-social/indigo/blob/main/atproto/syntax/handle.go#L10
let validateRegex = /^([a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$/

let \"MAX_SERVICE_HANDLE_LENGTH" = 18

let makeValidHandle = str => {
  let str = str->String.length > 20 ? str->String.slice(~start=0, ~end=20) : str
  str
  ->String.toLowerCase
  ->String.replaceRegExp(/^[^a-z0-9]+/g, "")
  ->String.replaceRegExp(/[^a-z0-9-]/g, "")
}

let createFullHandle = (name, domain) => {
  let name = (JsValue.isTruthy(name) ? name : "")->String.replaceRegExp(/[.]+$/, "")
  let domain = (JsValue.isTruthy(domain) ? domain : "")->String.replaceRegExp(/^[.]+/, "")
  name ++ "." ++ domain
}

let isInvalidHandle = handle => handle == "handle.invalid"

let sanitizeHandle = (handle, prefix, forceLeftToRight) => {
  let prefix = prefix->Option.getOr("")
  let forceLeftToRight = forceLeftToRight->Option.getOr(true)
  let lowercasedWithPrefix = prefix ++ handle->String.toLocaleLowerCase
  if isInvalidHandle(handle) {
    Lingui.global->Lingui.translate(Lingui.msg({message: "⚠Invalid Handle"}))
  } else if forceLeftToRight {
    Bidi.forceLTR(lowercasedWithPrefix)
  } else {
    lowercasedWithPrefix
  }
}

type isValidHandle = {
  handleChars: bool,
  hyphenStartOrEnd: bool,
  frontLengthNotTooShort: bool,
  frontLengthNotTooLong: bool,
  totalLength: bool,
  overall: bool,
}

// More checks from https://github.com/bluesky-social/atproto/blob/main/packages/pds/src/handle/index.ts#L72
let validateServiceHandle = (str, userDomain) => {
  let fullHandle = createFullHandle(str, userDomain)
  let handleChars =
    !JsValue.isTruthy(str) ||
    (validateRegex->RegExp.test(fullHandle) && !(str->String.includes(".")))
  let hyphenStartOrEnd = !(str->String.startsWith("-")) && !(str->String.endsWith("-"))
  let frontLengthNotTooShort = str->String.length >= 3
  let frontLengthNotTooLong = str->String.length <= \"MAX_SERVICE_HANDLE_LENGTH"
  let totalLength = fullHandle->String.length <= 253
  {
    handleChars,
    hyphenStartOrEnd,
    frontLengthNotTooShort,
    frontLengthNotTooLong,
    totalLength,
    overall: handleChars &&
    hyphenStartOrEnd &&
    frontLengthNotTooShort &&
    frontLengthNotTooLong &&
    totalLength,
  }
}
