let \"MESSAGE_GAP_THRESHOLD_MS": int
let \"CLUSTERED_MESSAGE_THRESHOLD_MS": int
let \"MESSAGE_BUBBLE_MAX_WIDTH": string
type chatPrefs = {allowIncoming: Nullable.t<string>, allowGroupInvites: Nullable.t<string>}
let canBeMessaged: Bindings.ProfileModeration.view => bool
let canBeAddedToGroup: Bindings.ProfileModeration.view => bool
let resolveAllowGroupInvites: Nullable.t<chatPrefs> => string
let localDateString: Date.t => string
let hasAlreadyReacted: (DmLexicon.message, option<string>, string) => bool
type relatedProfiles = Map.t<string, Bindings.ProfileModeration.view>

let filterBlockedReactions: (
  Nullable.t<array<DmLexicon.reaction>>,
  relatedProfiles,
) => array<DmLexicon.reaction>

let hasReachedReactionLimit: (DmLexicon.message, option<string>) => bool
type convoKind = [#group | #direct]

type convoWithDetails = {
  view: DmLexicon.convo,
  kind: convoKind,
  details: unknown,
  primaryMember: option<Bindings.ProfileModeration.view>,
  members: array<Bindings.ProfileModeration.view>,
}

@get external groupDetails: convoWithDetails => DmLexicon.groupDetails = "details"
type convoState = {status: string, convo: Nullable.t<convoWithDetails>}

type reactionInput = {
  convoState: convoState,
  primaryMember: Nullable.t<Bindings.ProfileModeration.view>,
  moderationOpts: Nullable.t<Bindings.ProfileModeration.options>,
}

let canReact: reactionInput => bool
let parseConvoView: (DmLexicon.convo, option<string>) => Null.t<convoWithDetails>

type reportSubject = {
  view?: [#convo],
  convoId: string,
  did?: string,
  message?: DmLexicon.message,
}

let getConvoReportSubject: (convoWithDetails, option<string>) => Null.t<reportSubject>
