module Lex = LexiconBindings

type base = {rev: string, convoId: string}
type sender = {did: string}
type message = {id: string, sender: sender}

type messageLog = {
  rev: string,
  convoId: string,
  message: unknown,
  relatedProfiles: Nullable.t<array<ProfileModeration.view>>,
}

type reaction = DmLexicon.reaction

type reactionLog = {
  rev: string,
  convoId: string,
  reaction: reaction,
  message: unknown,
  relatedProfiles: Nullable.t<array<ProfileModeration.view>>,
}

type systemMessage = {data: unknown}
type memberLog = {rev: string, convoId: string, message: systemMessage}

type memberAddedLog = {
  rev: string,
  convoId: string,
  message: systemMessage,
  relatedProfiles: array<ProfileModeration.view>,
}

type memberData = {member: sender}
type reactionView = {message: message, reaction: reaction}

type group = {
  memberCount: float,
  joinRequestCount: Nullable.t<float>,
  unreadJoinRequestCount: Nullable.t<float>,
  lockStatus: string,
}

@get external revision: GroupChatQueryTypes.convo => string = "rev"
@get external rawTag: unknown => Nullable.t<string> = "$type"

// The SDK's union is open, but dispatch only uses its actual $type tag.
// Each recognized arm still goes through the real schema predicate before
// reading its typed payload. Future tags are ignored.
let tag = raw =>
  if typeof(raw) == #object && JsValue.isTruthy(raw) {
    rawTag(raw)
  } else {
    Nullable.undefined
  }

let handle = (schema, raw, f) =>
  switch Lex.asType(schema, raw) {
  | Nullable.Value(log) => f(log)
  | _ => ()
  }

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logBeginConvo: Lex.schema<base> = "logBeginConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logLeaveConvo: Lex.schema<base> = "logLeaveConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logReadMessage: Lex.schema<base> = "logReadMessage"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logReadConvo: Lex.schema<base> = "logReadConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logAcceptConvo: Lex.schema<base> = "logAcceptConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logMuteConvo: Lex.schema<base> = "logMuteConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logUnmuteConvo: Lex.schema<base> = "logUnmuteConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logLockConvo: Lex.schema<base> = "logLockConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logUnlockConvo: Lex.schema<base> = "logUnlockConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logLockConvoPermanently: Lex.schema<base> = "logLockConvoPermanently"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logCreateJoinLink: Lex.schema<base> = "logCreateJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logEditJoinLink: Lex.schema<base> = "logEditJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logEnableJoinLink: Lex.schema<base> = "logEnableJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logDisableJoinLink: Lex.schema<base> = "logDisableJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logEditGroup: Lex.schema<base> = "logEditGroup"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logApproveJoinRequest: Lex.schema<base> = "logApproveJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logRejectJoinRequest: Lex.schema<base> = "logRejectJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logIncomingJoinRequest: Lex.schema<base> = "logIncomingJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logReadJoinRequests: Lex.schema<base> = "logReadJoinRequests"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logOutgoingJoinRequest: Lex.schema<base> = "logOutgoingJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logWithdrawIncomingJoinRequest: Lex.schema<base> = "logWithdrawIncomingJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logWithdrawOutgoingJoinRequest: Lex.schema<base> = "logWithdrawOutgoingJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logCreateMessage: Lex.schema<messageLog> = "logCreateMessage"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logDeleteMessage: Lex.schema<messageLog> = "logDeleteMessage"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logAddReaction: Lex.schema<reactionLog> = "logAddReaction"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logRemoveReaction: Lex.schema<reactionLog> = "logRemoveReaction"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logAddMember: Lex.schema<memberAddedLog> = "logAddMember"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logMemberJoin: Lex.schema<memberAddedLog> = "logMemberJoin"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logRemoveMember: Lex.schema<memberLog> = "logRemoveMember"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external logMemberLeave: Lex.schema<memberLog> = "logMemberLeave"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external messageView: Lex.schema<message> = "messageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external deletedMessageView: Lex.schema<message> = "deletedMessageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external messageAndReactionView: Lex.schema<reactionView> = "messageAndReactionView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupConvo: Lex.schema<group> = "groupConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external systemMessageDataAddMember: Lex.schema<memberData> = "systemMessageDataAddMember"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external systemMessageDataRemoveMember: Lex.schema<memberData> = "systemMessageDataRemoveMember"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external systemMessageDataMemberJoin: Lex.schema<memberData> = "systemMessageDataMemberJoin"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external systemMessageDataMemberLeave: Lex.schema<memberData> = "systemMessageDataMemberLeave"

let asMessage = raw =>
  switch Lex.asType(deletedMessageView, raw) {
  | Nullable.Value(message) => Nullable.make(message)
  | _ => Lex.asType(messageView, raw)
  }
