module Lex = LexiconBindings
module Profile = ProfileModeration

type sender = {did: string}

type reaction = {sender: sender, value: string, createdAt: string}

type message = {
  sender: Nullable.t<sender>,
  text: string,
  sentAt: string,
  embed: Nullable.t<unknown>,
  reactions: Nullable.t<array<reaction>>,
}

type messageAndReaction = {reaction: reaction, message: message}

type convo = {
  id: string,
  lastMessage: Nullable.t<unknown>,
  lastReaction: Nullable.t<unknown>,
  members: array<Profile.view>,
  kind: unknown,
}

type recordEmbed = {record: unknown}
type author = {handle: string}
type recordView = {uri: string, author: author, embeds: Nullable.t<array<unknown>>}
type externalCard = {uri: string}
type externalView = {@as("external") external_: externalCard}
type joinLink = {joinLinkPreview: unknown}
type linkPreview = {code: string, name: string, memberCount: float, memberLimit: float}
type memberData = {member: sender}
type editGroup = {newName: Nullable.t<string>}
type groupDetails = {name: string, lockStatus: string}
type groupMember = {role: string}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external messageView: Lex.schema<message> = "messageView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external messageAndReactionView: Lex.schema<messageAndReaction> = "messageAndReactionView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupConvo: Lex.schema<groupDetails> = "groupConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external directConvo: Lex.schema<unknown> = "directConvo"

@module("#/lexicons") @scope(("chat", "bsky", "actor", "defs"))
external groupConvoMember: Lex.schema<groupMember> = "groupConvoMember"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external recordEmbed: Lex.schema<recordEmbed> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external recordView: Lex.schema<recordView> = "viewRecord"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external externalView: Lex.schema<externalView> = "view"

@module("#/lexicons") @scope(("chat", "bsky", "embed", "joinLink"))
external joinLink: Lex.schema<joinLink> = "view"

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external joinLinkPreview: Lex.schema<linkPreview> = "joinLinkPreviewView"

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external disabledJoinLinkPreview: Lex.schema<unknown> = "disabledJoinLinkPreviewView"

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external invalidJoinLinkPreview: Lex.schema<unknown> = "invalidJoinLinkPreviewView"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external addMember: Lex.schema<memberData> = "systemMessageDataAddMember"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external removeMember: Lex.schema<memberData> = "systemMessageDataRemoveMember"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external memberJoin: Lex.schema<memberData> = "systemMessageDataMemberJoin"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external memberLeave: Lex.schema<memberData> = "systemMessageDataMemberLeave"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external lockConvo: Lex.schema<unknown> = "systemMessageDataLockConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external unlockConvo: Lex.schema<unknown> = "systemMessageDataUnlockConvo"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external endConvo: Lex.schema<unknown> = "systemMessageDataLockConvoPermanently"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external editGroup: Lex.schema<editGroup> = "systemMessageDataEditGroup"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external createJoinLink: Lex.schema<unknown> = "systemMessageDataCreateJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external editJoinLink: Lex.schema<unknown> = "systemMessageDataEditJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external enableJoinLink: Lex.schema<unknown> = "systemMessageDataEnableJoinLink"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external disableJoinLink: Lex.schema<unknown> = "systemMessageDataDisableJoinLink"
