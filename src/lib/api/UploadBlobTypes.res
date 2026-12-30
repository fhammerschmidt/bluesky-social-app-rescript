@unboxed
type input = Uri(string) | Blob(BrowserMedia.blob)

// Validate the real JS union at its public boundary as the original did.
@unboxed
type runtimeInput =
  | Uri(string)
  | Blob(BrowserMedia.blob)
  | InvalidObject(dict<unknown>)
  | InvalidNumber(float)
  | InvalidBoolean(bool)
  | InvalidBigInt(bigint)
  | InvalidSymbol(Symbol.t)
  | InvalidFunction(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

@inline
let runtimeInput = (input: input) => (input :> runtimeInput)

let upload = async (client, blob, encoding) => {
  let response = await RescriptAtproto.Client.uploadBlob(client, blob, {encoding: encoding})
  ({blob: response.body.blob}: RescriptAtproto.Client.uploadBody)
}

let invalidInput = input =>
  JsError.TypeError.throwWithMessage(`Invalid uploadBlob input: ${(typeof(input) :> string)}`)
