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

type policy = {key: string, link: string, displayName: string}
@get external optionalPolicyName: policy => option<string> = "displayName"
@get_index external itemAt: (array<'a>, int) => Nullable.t<'a> = ""
let first = items => itemAt(items, 0)

let isPostSubject = subject =>
  hasUri(subject) &&
  RescriptAtproto.AtUri.isUriString(uri(subject), {strict: false}) &&
  RescriptAtproto.AtUri.make(uri(subject))->RescriptAtproto.AtUri.collection == "app.bsky.feed.post"

type action = {
  id: float,
  @as("type") kind: string,
  createdAt: string,
  reversedAt: Nullable.t<string>,
  expiresAt: Nullable.t<string>,
  policies: Nullable.t<array<policy>>,
  labels: Nullable.t<array<string>>,
}

@get external nullableCreatedAt: action => Nullable.t<string> = "createdAt"

type enforcement = {state: string, labels?: array<string>, expiresAt?: string}

type appeal = {
  state: string,
  outcome?: string,
  appealedAction?: string,
  resolutionAction?: string,
  appealedAt: Nullable.t<string>,
  resolvedAt: Nullable.t<string>,
}

type actionedSubject = {
  src: string,
  subject: subject,
  enforcement: enforcement,
  latestAction: Nullable.t<action>,
  isRead: bool,
  availableActions: option<array<string>>,
  appeal: Nullable.t<appeal>,
  updatedAt: string,
  createdAt: string,
}

type reportsSummary = {reasonTypes: array<string>, lastReportedOn: string, firstReportedOn: string}

type detail = {
  src: string,
  cursor: option<string>,
  isRead: bool,
  updatedAt: string,
  createdAt: string,
  record: unknown,
  account: Nullable.t<AccountData.accountPreview>,
  reports: Nullable.t<reportsSummary>,
  availableActions: option<array<string>>,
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
