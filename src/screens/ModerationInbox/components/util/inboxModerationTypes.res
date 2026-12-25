// Open app-generated Ozone Lexicon objects retain raw metadata and identity.
type subject
@get external uri: subject => string = "uri"
@get external cid: subject => string = "cid"
let hasCid = (subject: subject) => Bindings.JsObject.hasProperty(subject, "cid")
let matchesCid = (subject, expected) => hasCid(subject) && cid(subject) == expected
let hasDid = (subject: subject) => Bindings.JsObject.hasProperty(subject, "did")
let hasUri = (subject: subject) => Bindings.JsObject.hasProperty(subject, "uri")
let hasConvo = (subject: subject) => Bindings.JsObject.hasProperty(subject, "convoId")
let hasMessage = (subject: subject) => Bindings.JsObject.hasProperty(subject, "messageId")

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
