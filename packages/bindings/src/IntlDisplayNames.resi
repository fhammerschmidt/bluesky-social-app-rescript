type t
let available: unit => bool

type options = {
  @as("type") kind: [#language | #region],
  fallback: [#none],
  languageDisplay?: [#standard],
}

let make: (array<string>, options) => t
let nameFor: (t, string) => option<string>
let isRangeError: JsPromise.reason => bool
