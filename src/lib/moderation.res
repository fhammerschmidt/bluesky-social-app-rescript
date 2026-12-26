module Cause = UseModerationCauseDescription
module Info = UseLabelInfo

type selfLabel = [#sexual | #nudity | #porn | #"graphic-media"]
let \"ADULT_CONTENT_LABELS": array<selfLabel> = [#sexual, #nudity, #porn]
let \"OTHER_SELF_LABELS": array<selfLabel> = [#"graphic-media"]
let \"SELF_LABELS" = Array.concat(\"ADULT_CONTENT_LABELS", \"OTHER_SELF_LABELS")

@get external listUri: Cause.sourceList => string = "uri"
@get external filters: ProfileModeration.ui => array<Cause.cause> = "filters"
@get_index external filterAt: (array<Cause.cause>, int) => Cause.cause = ""
@send external at: (array<Cause.cause>, int) => Nullable.t<Cause.cause> = "at"
@send external findIndexRaw: (array<Cause.cause>, Cause.cause => bool) => int = "findIndex"

let getModerationCauseKey = (cause: Cause.cause) => {
  let source = switch cause.source.kind {
  | "labeler" => cause.source.did
  | "list" => cause.source.list->listUri
  | _ => "user"
  }
  cause.kind == "label" ? `label:${cause.label.val}:${source}` : `${cause.kind}:${source}`
}

let isJustAMute = modui =>
  modui->filters->Array.length == 1 && (modui->filters->filterAt(0)).kind == "muted"

@get
external profileLabels: ProfileModeration.view => Nullable.t<array<UseLabelInfo.label>> = "labels"

let labelIsHideableOffense = (label: Info.label) =>
  ["!hide", "!takedown"]->Array.includes(label.val)

let moduiContainsHideableOffense = modui =>
  switch modui->filters->at(0) {
  | Nullable.Value(label) if label.kind == "label" => labelIsHideableOffense(label.label)
  | _ => false
  }

/** Filters system labels and the viewer's own bot self-label. */
let filterUserFacingLabels = (labels: array<Info.label>, account) =>
  labels->Array.filter(label =>
    !(label.val->String.startsWith("!")) && !(label.val == "bot" && Some(label.src) === account)
  )

type labelerTitle = {displayName: Nullable.t<string>, handle: string}

let getLabelingServiceTitle = (profile: labelerTitle) =>
  switch profile.displayName {
  | Nullable.Value(name) if JsValue.isTruthy(name) =>
    DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
  | _ => Handles.sanitizeHandle(profile.handle, Some("@"), None)
  }

@module("@bsky/sdk/moderation") external definitions: dict<Info.definition> = "LABELS"
@get_index external getDefinition: (dict<Info.definition>, string) => option<Info.definition> = ""

let lookupLabelValueDefinition = (labelValue, customDefs: Nullable.t<array<Info.definition>>) => {
  let def = if labelValue->String.startsWith("!") {
    None
  } else {
    customDefs
    ->Nullable.toOption
    ->Option.flatMap(d => d->Array.find(d => d.identifier == labelValue))
  }
  switch def {
  | Some(def) => Some(def)
  | None => definitions->getDefinition(labelValue)
  }
}

@unboxed
type labelerRef = Did(string) | View(Info.labeler)

let labelerDid = labeler =>
  switch labeler {
  | Did(did) => did
  | View(labeler) => labeler.creator.did
  }

@module("@atproto/lex") @scope("Client")
external appLabelers: array<string> = "appLabelers"

let isAppLabeler = labeler => appLabelers->Array.includes(labelerDid(labeler))

type labelerPreference = {did: string}
type prefs = {labelers: array<labelerPreference>}
@get external prefs: ProfileModeration.options => prefs = "prefs"

@unboxed
type subscription = App(bool) | Subscribed(labelerPreference)

let isLabelerSubscribed = (labeler, modOpts) => {
  let did = labelerDid(labeler)
  if isAppLabeler(Did(did)) {
    Some(App(true))
  } else {
    (modOpts->prefs).labelers->Array.find(l => l.did == did)->Option.map(l => Subscribed(l))
  }
}

type subject = {uri?: string, cid?: string, did?: string}
type subjectResult = {subject: subject}
type labelProps = {label: Info.label}
@get external cid: Info.label => Nullable.t<string> = "cid"

let useLabelSubject = (props: labelProps) => {
  let label = props.label
  React.useMemo1(() => {
    let uri = label.uri
    {
      subject: switch label->cid {
      | Nullable.Value(cid) if JsValue.isTruthy(cid) => {uri, cid}
      | _ => {did: uri}
      },
    }
  }, [label])
}

let unique = (value, index, array) =>
  array->findIndexRaw(item => getModerationCauseKey(item) == getModerationCauseKey(value)) == index

// App-owned cause projections retain the exact SDK array and first element.
@get external blurs: ProfileModeration.ui => array<Cause.cause> = "blurs"
@get_index external rawBlurAt: (array<Cause.cause>, int) => option<Cause.cause> = ""
let firstBlur = ui => rawBlurAt(blurs(ui), 0)

@get external downgraded: Cause.cause => option<bool> = "downgraded"

let getBlurrableFilter = ui =>
  filters(ui)->Array.find(cause => !JsValue.isTruthy(downgraded(cause)))

@get external rawDefinition: Cause.cause => Info.definition = "labelDef"

let hasNoPwi = ui =>
  blurs(ui)
  ->Array.find(cause =>
    cause.kind == "label" && rawDefinition(cause).identifier == "!no-unauthenticated"
  )
  ->JsValue.isTruthy

@get external alerts: ProfileModeration.ui => array<Cause.cause> = "alerts"
@get external informs: ProfileModeration.ui => array<Cause.cause> = "informs"
@get external inform: ProfileModeration.ui => bool = "inform"
