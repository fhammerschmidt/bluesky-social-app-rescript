// Open app-generated Ozone Lexicon objects retain raw metadata and identity.
type subject
@get external uri: subject => string = "uri"
@get external cid: subject => string = "cid"
@get external optionalCid: subject => option<string> = "cid"
@get external did: subject => string = "did"
@get external convoId: subject => string = "convoId"
let hasCid = (subject: subject) => Bindings.JsObject.hasProperty(subject, "cid")
let matchesCid = (subject, expected) => hasCid(subject) && cid(subject) == expected
let hasDid = (subject: subject) => Bindings.JsObject.hasProperty(subject, "did")
let hasUri = (subject: subject) => Bindings.JsObject.hasProperty(subject, "uri")
let hasConvo = (subject: subject) => Bindings.JsObject.hasProperty(subject, "convoId")
let hasMessage = (subject: subject) => Bindings.JsObject.hasProperty(subject, "messageId")

let parsedUri = subject =>
  if (
    hasUri(subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(subject), "uri")) == #string &&
    RescriptAtproto.AtUri.isUriString(uri(subject), {strict: false})
  ) {
    Some(RescriptAtproto.AtUri.make(uri(subject)))
  } else {
    None
  }

type reportRow = {
  id: float,
  src: string,
  isRead: bool,
  status: string,
  subject: subject,
  updatedAt: string,
  lastActionTaken?: string,
}

type reportSummary = {subject: subject, status: string, createdAt: string, updatedAt: string}
type resolution = {outcome: string, resolvedAt: Nullable.t<string>, actionTaken?: string}

type action = {
  id: float,
  @as("type") kind: string,
  createdAt: string,
  reversedAt: Nullable.t<string>,
  expiresAt: Nullable.t<string>,
}

type enforcement = {state: string}

type appeal = {
  state: string,
  outcome?: string,
  appealedAt: Nullable.t<string>,
  resolvedAt: Nullable.t<string>,
}

type detail = {
  subject: subject,
  actions: array<action>,
  enforcement: enforcement,
  appeal: Nullable.t<appeal>,
}

@get_index external firstAction: (array<action>, int) => option<action> = ""
type accountStatus = {enforcement: Nullable.t<string>, hosting: Nullable.t<string>}
type subjectStatus = {takendown: bool, deleted: bool}

type reportStatus = {
  accountStatus: Nullable.t<accountStatus>,
  subjectStatus: Nullable.t<subjectStatus>,
}
