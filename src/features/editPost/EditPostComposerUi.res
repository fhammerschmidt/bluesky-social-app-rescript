module PostView = RescriptAtproto.PostView
module Lex = LexiconBindings

type record = {
  text: string,
  facets: option<array<SdkRichText.facet>>,
  embed: Nullable.t<Lex.recordEmbed>,
  labels: Nullable.t<Lex.labelSet>,
  langs: Nullable.t<array<string>>,
  topic: Nullable.t<PostPresentationUi.topic>,
  reply: Nullable.t<PostPresentationUi.reply>,
}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: Lex.schema<record> = "post"

@get external postRecord: PostView.t => Nullable.t<record> = "record"
@get external postEmbed: PostView.t => Nullable.t<Lex.viewEmbed> = "embed"

type profileQueryInput = {did: option<string>}
type profileQueryResult = {data: Nullable.t<ProfileModeration.view>}

@module("#/state/queries/profile")
external useProfileQuery: profileQueryInput => profileQueryResult = "useProfileQuery"

type composerControls = {closeComposer: unit => unit}

@module("#/state/shell/composer")
external useComposerControls: unit => composerControls = "useComposerControls"

type dialogControls = {closeAllDialogs: unit => bool}

@module("#/state/dialogs")
external useDialogStateControlContext: unit => dialogControls = "useDialogStateControlContext"

@module("#/state/preferences/languages")
external toPostLanguages: string => array<string> = "toPostLanguages"

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isIpad: bool = "IS_IPAD"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"
@module("#/lib/constants") external maxGraphemeLength: float = "MAX_GRAPHEME_LENGTH"

@module("./EditPostErrors") @instanceOf("PostChangedError")
type postChangedError = private JsError.t

@module("./EditPostErrors") @instanceOf("EditNotConfirmedError")
type editNotConfirmedError = private JsError.t

module ErrorView = {
  @@warning("-37")

  @unboxed
  type reason =
    | PostChanged(postChangedError)
    | NotConfirmed(editNotConfirmedError)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external fromRaw: JsPromise.reason => reason = "%identity"
}

let errorKind = reason =>
  switch ErrorView.fromRaw(reason) {
  | ErrorView.PostChanged(_) => #PostChanged
  | NotConfirmed(_) => #NotConfirmed
  | _ => #Unknown
  }

type sessionMetric = {
  uri: string,
  textChanged: bool,
  langsChanged: bool,
  altTextChanged: bool,
  labelsAdded: bool,
  timeRemainingMs: float,
  durationMs: float,
  reason?: [#PostChanged | #NotConfirmed | #Unknown],
}

@send
external metric: (
  PostUi.analytics,
  [#"post:edit:cancel" | #"post:edit:timeUp" | #"post:edit:save" | #"post:edit:error"],
  sessionMetric,
) => unknown = "metric"

type saveCallbacks = {onSuccess: unit => unit, onError: JsPromise.reason => unit}

@get
external editPost: ReactQuery.variableMutationResult<
  UseEditPostMutation.input,
  UseEditPostMutation.result,
> => (UseEditPostMutation.input, saveCallbacks) => unit = "mutate"

@get
external editPending: ReactQuery.variableMutationResult<
  UseEditPostMutation.input,
  UseEditPostMutation.result,
> => bool = "isPending"

@obj
external avatarProps: (
  ~avatar: Nullable.t<string>,
  ~size: float,
  ~\"type": AvatarReadOnly.kind,
  ~style: NativeStyle.t,
) => AvatarReadOnly.props = ""

@obj external embedProps: (~embed: Lex.viewEmbed) => PostEmbed.embedProps = ""
