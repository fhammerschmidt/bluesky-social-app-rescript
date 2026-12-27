module Types = GroupChatQueryTypes
module Log = ChatListLogTypes
module Core = ConversationListCore

type revisionOnly = {rev: string}
type readRevision = {@as("unreadCount") nextUnread: float, @as("rev") readRev: string}
type muteRevision = {@as("muted") nextMuted: bool, @as("rev") muteRev: string}
type statusRevision = {@as("status") nextStatus: [#accepted], @as("rev") statusRev: string}
type lastMessageRevision = {@as("rev") messageRev: string, lastMessage: unknown}

type messageUpdate = {
  members: array<ProfileModeration.view>,
  @as("rev") newMessageRev: string,
  @as("lastMessage") newLastMessage: unknown,
  @as("unreadCount") newUnread: float,
}

type groupRevision = {kind: Log.group, @as("rev") groupRev: string}
type lockOverride = {@as("lockStatus") nextLock: string}

type unlockOverride = {
  @as("lockStatus") unlockedStatus: string,
  @as("lockStatusModerationOverride") moderationOverride: bool,
}

type joinCountOverride = {joinRequestCount: option<float>, unreadJoinRequestCount: option<float>}
type joinUnreadOverride = {@as("unreadJoinRequestCount") joinUnread: float}
type memberCountOverride = {@as("memberCount") nextMemberCount: float}

type memberRevision = {
  @as("rev") memberRev: string,
  @as("members") nextMembers: array<ProfileModeration.view>,
  @as("kind") memberKind: Log.group,
}

type reactionSeed = {@as("$type") reactionTag: string, reaction: Log.reaction, message: unknown}

type reactionRevision = {
  @as("members") reactionMembers: array<ProfileModeration.view>,
  lastReaction: reactionSeed,
  @as("rev") reactionRev: string,
}

type removeReactionRevision = {
  @as("lastReaction") removedReaction: option<unknown>,
  @as("rev") removedReactionRev: string,
}

let withRevGuard = (rev, f, convo) => rev <= Log.revision(convo) ? convo : f(convo)
let markRead = (rev, convo) => Types.copyUpdate(convo, () => {nextUnread: 0.0, readRev: rev})

let setMuted = (rev, muted, convo) =>
  Types.copyUpdate(convo, () => {nextMuted: muted, muteRev: rev})

let accept = (rev, convo) => Types.copyUpdate(convo, () => {nextStatus: #accepted, statusRev: rev})

let deleteMessage = (log: Log.messageLog, convo: Types.convo) =>
  switch Log.asMessage(log.message) {
  | Nullable.Value(message) =>
    switch Log.asMessage(convo.lastMessage) {
    | Nullable.Value(lastMessage) if message.id == lastMessage.id =>
      Types.copyUpdate(convo, () => {messageRev: log.rev, lastMessage: log.message})
    | _ => convo
    }
  | _ => convo
  }

let relatedProfiles = (raw, members) =>
  raw
  ->Nullable.toOption
  ->Option.getOr([])
  ->Array.filter(profile =>
    !(
      members->Array.some(member => ProfileModeration.did(member) == ProfileModeration.did(profile))
    )
  )

let newMessageUpdate = (log: Log.messageLog, convo: Types.convo, currentConvoId, currentDid) => {
  let newProfiles = relatedProfiles(log.relatedProfiles, convo.members)
  Types.copyUpdate(convo, () => {
    members: GroupMemberCache.concatenateMembers(convo.members, newProfiles),
    newMessageRev: log.rev,
    newLastMessage: log.message,
    newUnread: if Some(convo.id) === currentConvoId {
      0.0
    } else {
      switch Log.asMessage(log.message) {
      | Nullable.Value(message) if Some(message.sender.did) !== currentDid =>
        Core.unreadCount(convo) + 1.0
      | _ => Core.unreadCount(convo)
      }
    },
  })
}

let setGroupLock = (rev, lockStatus, convo: Types.convo) =>
  switch LexiconBindings.asType(Log.groupConvo, convo.kind) {
  | Nullable.Value(group) =>
    Types.copyUpdate(convo, () => {
      kind: if lockStatus == "unlocked" {
        Types.copyUpdate(group, () => {unlockedStatus: lockStatus, moderationOverride: false})
      } else {
        Types.copyUpdate(group, () => {nextLock: lockStatus})
      },
      groupRev: rev,
    })
  | _ => Types.copyUpdate(convo, () => {rev: rev})
  }

let applyJoinRequestCountDelta = (rev, delta, convo: Types.convo) =>
  switch LexiconBindings.asType(Log.groupConvo, convo.kind) {
  | Nullable.Value(group) =>
    let bump = current => {
      let next = Math.max(0.0, current->Nullable.toOption->Option.getOr(0.0) + delta)
      next == 0.0 ? None : Some(next)
    }
    Types.copyUpdate(convo, () => {
      kind: Types.copyUpdate(group, () => {
        joinRequestCount: bump(group.joinRequestCount),
        unreadJoinRequestCount: bump(group.unreadJoinRequestCount),
      }),
      groupRev: rev,
    })
  | _ => Types.copyUpdate(convo, () => {rev: rev})
  }

let markJoinRequestsRead = (rev, convo: Types.convo) =>
  switch LexiconBindings.asType(Log.groupConvo, convo.kind) {
  | Nullable.Value(group) =>
    Types.copyUpdate(convo, () => {
      kind: Types.copyUpdate(group, () => {joinUnread: 0.0}),
      groupRev: rev,
    })
  | _ => Types.copyUpdate(convo, () => {rev: rev})
  }

let addMemberToConvoView = (member, rev, alreadyKnownMember, convo: Types.convo) =>
  switch LexiconBindings.asType(Log.groupConvo, convo.kind) {
  | Nullable.Value(group) =>
    let nextMembers =
      convo.members->Array.some(m => ProfileModeration.did(m) == ProfileModeration.did(member))
        ? convo.members
        : JsArray.concatValue(convo.members, member)
    Types.copyUpdate(convo, () => {
      memberRev: rev,
      nextMembers,
      memberKind: Types.copyUpdate(group, () => {
        nextMemberCount: alreadyKnownMember ? group.memberCount : group.memberCount + 1.0,
      }),
    })
  | _ => convo
  }

let removeMemberFromConvoView = (did, rev, alreadyRemovedMember, convo: Types.convo) =>
  switch LexiconBindings.asType(Log.groupConvo, convo.kind) {
  | Nullable.Value(group) =>
    let nextMembers = convo.members->Array.filter(m => ProfileModeration.did(m) != did)
    Types.copyUpdate(convo, () => {
      memberRev: rev,
      nextMembers,
      memberKind: Types.copyUpdate(group, () => {
        nextMemberCount: alreadyRemovedMember
          ? group.memberCount
          : Math.max(0.0, group.memberCount - 1.0),
      }),
    })
  | _ => convo
  }

let addReaction = (log: Log.reactionLog, convo: Types.convo) => {
  let newProfiles = relatedProfiles(log.relatedProfiles, convo.members)
  Types.copyUpdate(convo, () => {
    reactionMembers: GroupMemberCache.concatenateMembers(convo.members, newProfiles),
    lastReaction: {
      reactionTag: "chat.bsky.convo.defs#messageAndReactionView",
      reaction: log.reaction,
      message: log.message,
    },
    reactionRev: log.rev,
  })
}

let removeReaction = (log: Log.reactionLog, convo: Types.convo) => {
  if convo.id != log.convoId {
    convo
  } else {
    switch LexiconBindings.asType(Log.messageAndReactionView, convo.lastReaction) {
    | Nullable.Value(lastReaction) =>
      switch LexiconBindings.asType(Log.messageView, log.message) {
      | Nullable.Value(message)
        if lastReaction.message.id == message.id &&
        lastReaction.reaction.sender.did == log.reaction.sender.did &&
        lastReaction.reaction.value == log.reaction.value =>
        Types.copyUpdate(convo, () => {removedReaction: None, removedReactionRev: log.rev})
      | _ => convo
      }
    | _ => convo
    }
  }
}
