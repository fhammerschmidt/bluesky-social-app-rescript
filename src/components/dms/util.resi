let \"MESSAGE_GAP_THRESHOLD_MS": int
let \"CLUSTERED_MESSAGE_THRESHOLD_MS": int
let \"MESSAGE_BUBBLE_MAX_WIDTH": string
type chatPrefs = ProfileModeration.chatPreferences
let canBeMessaged: ProfileModeration.view => bool
let canBeAddedToGroup: ProfileModeration.view => bool
let chatPrefs: ProfileModeration.view => option<chatPrefs>
let resolveAllowGroupInvites: Nullable.t<chatPrefs> => string
let localDateString: Date.t => string
let hasAlreadyReacted: (DmLexicon.message, option<string>, string) => bool
type relatedProfiles = Map.t<string, ProfileModeration.view>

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
  primaryMember: option<ProfileModeration.view>,
  members: array<ProfileModeration.view>,
}

@get external groupDetails: convoWithDetails => DmLexicon.groupDetails = "details"
type convoState = {status: string, convo: Nullable.t<convoWithDetails>}

type reactionInput = {
  convoState: convoState,
  primaryMember: Nullable.t<ProfileModeration.view>,
  moderationOpts: Nullable.t<ProfileModeration.options>,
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
