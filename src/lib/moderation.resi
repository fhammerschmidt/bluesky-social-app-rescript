type selfLabel = [#sexual | #nudity | #porn | #"graphic-media"]
let \"ADULT_CONTENT_LABELS": array<selfLabel>
let \"OTHER_SELF_LABELS": array<selfLabel>
let \"SELF_LABELS": array<selfLabel>
let getModerationCauseKey: UseModerationCauseDescription.cause => string
let isJustAMute: Bindings.ProfileModeration.ui => bool
let moduiContainsHideableOffense: Bindings.ProfileModeration.ui => bool
let labelIsHideableOffense: UseLabelInfo.label => bool
let filterUserFacingLabels: (array<UseLabelInfo.label>, option<string>) => array<UseLabelInfo.label>
type labelerTitle = {displayName: Nullable.t<string>, handle: string}
let getLabelingServiceTitle: labelerTitle => string

let lookupLabelValueDefinition: (
  string,
  Nullable.t<array<UseLabelInfo.definition>>,
) => option<UseLabelInfo.definition>

@unboxed
type labelerRef = Did(string) | View(UseLabelInfo.labeler)

let isAppLabeler: labelerRef => bool
type labelerPreference = {did: string}

@unboxed
type subscription = App(bool) | Subscribed(labelerPreference)

let isLabelerSubscribed: (labelerRef, Bindings.ProfileModeration.options) => option<subscription>
type subject = {uri?: string, cid?: string, did?: string}
type subjectResult = {subject: subject}
type labelProps = {label: UseLabelInfo.label}
let useLabelSubject: labelProps => subjectResult

let unique: (
  UseModerationCauseDescription.cause,
  int,
  array<UseModerationCauseDescription.cause>,
) => bool

let blurs: Bindings.ProfileModeration.ui => array<UseModerationCauseDescription.cause>
let firstBlur: Bindings.ProfileModeration.ui => option<UseModerationCauseDescription.cause>

let getBlurrableFilter: Bindings.ProfileModeration.ui => option<UseModerationCauseDescription.cause>
let hasNoPwi: Bindings.ProfileModeration.ui => bool

let alerts: Bindings.ProfileModeration.ui => array<UseModerationCauseDescription.cause>
let informs: Bindings.ProfileModeration.ui => array<UseModerationCauseDescription.cause>
let inform: Bindings.ProfileModeration.ui => bool
