@module("#/lib/api/resolve") @instanceOf("EmbeddingDisabledError")
type embeddingDisabledError = private JsError.t

@unboxed
type quoteError =
  | EmbeddingDisabled(embeddingDisabledError)
  | OtherObject(dict<unknown>)
  | OtherString(string)
  | OtherNumber(float)
  | OtherBoolean(bool)
  | OtherBigInt(bigint)
  | OtherSymbol(Symbol.t)
  | OtherFunction(unit => unknown)

type resolved

let useQuoteValidation: (
  option<string>,
  Nullable.t<resolved>,
  Nullable.t<quoteError>,
  ComposerDraftTypes.thread,
  ComposerDraftTypes.action => unknown,
) => unit

type queryResult = {data: Nullable.t<resolved>}
let hasUnavailableChatInvite: array<queryResult> => bool
let useDraftSaveError: unit => unknown => string
let reportDraftSaved: (ComposerClose.analytics, array<ComposerDraftTypes.post>, bool) => unit

let validatePublishPolls: (
  array<ComposerDraftTypes.post>,
  ComposerDraftTypes.action => unknown,
  (float => float) => unit,
) => bool

let forEachShareableInvite: (array<queryResult>, string => unit) => unit
