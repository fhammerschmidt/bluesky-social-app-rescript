module Client = RescriptAtproto.Client
module Lex = LexiconBindings

type convo = DmLexicon.convo

type link = {
  @as("$type") tag?: string,
  code: string,
  enabledStatus: string,
  joinRule: string,
  requireApproval: bool,
  createdAt: string,
}

type group = {joinLink: option<link>}
type updateRule = {joinRule: string, requireApproval: bool}
type updateParams = {convoId: string, joinRule: string, requireApproval: bool}
type convoParams = {convoId: string}
type codeParams = {code: string}
type linkResponse = {joinLink: link}
type joinResponse = {status: string, convo: Nullable.t<convo>}
type withdrawalResponse = {}
type viewer = {requestedAt: option<string>}
type activePreview = {code: string, convoId: string, viewer: option<viewer>}
type previewOverride = {@as("viewer") updatedViewer: viewer}
type previewData = {joinLinkPreviews: array<unknown>}
type previewParams = {codes: array<string>}
type page = {convos: array<convo>, cursor: option<string>}
type listData = {pages: array<page>, pageParams: array<option<string>>}
type listPagesOverride = {@as("pages") updatedListPages: array<page>}
type pageConvosOverride = {@as("convos") updatedPageConvos: array<convo>}

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external activePreviewSchema: Lex.schema<activePreview> = "joinLinkPreviewView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: Lex.schema<group> = "groupConvo"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external getJoinLinkPreviews: Client.method<previewParams, previewData> = "getJoinLinkPreviews"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external createJoinLink: Client.method<updateParams, linkResponse> = "createJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external editJoinLink: Client.method<updateParams, linkResponse> = "editJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external disableJoinLink: Client.method<convoParams, linkResponse> = "disableJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external enableJoinLink: Client.method<convoParams, linkResponse> = "enableJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external requestJoin: Client.method<codeParams, joinResponse> = "requestJoin"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external withdrawJoinRequest: Client.method<convoParams, withdrawalResponse> = "withdrawJoinRequest"

type mutationCallbacks<'result> = {onSuccess?: 'result => unit, onError?: JsPromise.reason => unit}
type safeLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"
@module("#/logger") @scope("logger") external logRawError: JsPromise.reason => unit = "error"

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

type kindOverride = {@as("kind") updatedKind: group}

type editOverride = {
  @as("joinRule") updatedRule: string,
  @as("requireApproval") updatedApproval: bool,
}

type statusOverride = {@as("enabledStatus") updatedStatus: string}

// A pure copy used both by accepted-request navigation and list-cache updates.
// Keep it separate from query hooks and their module initialization.
type acceptedStatus = {@as("status") acceptedStatus: [#accepted]}
let acceptedConvo = (convo: convo): convo => copyUpdate(convo, () => {acceptedStatus: #accepted})
