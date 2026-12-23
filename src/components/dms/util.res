module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
module Dm = DmLexicon
module Lex = LexiconBindings

let \"MESSAGE_GAP_THRESHOLD_MS" = 60 * 60 * 1000
let \"CLUSTERED_MESSAGE_THRESHOLD_MS" = 5 * 60 * 1000
type widthOptions = {web: string, @as("default") default_: string}
@module("#/alf") external platform: widthOptions => string = "platform"
let \"MESSAGE_BUBBLE_MAX_WIDTH" = platform({web: "80%", default_: "85%"})

type chatPrefs = {allowIncoming: Nullable.t<string>, allowGroupInvites: Nullable.t<string>}
type associated = {chat: Nullable.t<chatPrefs>}
type viewer = {followedBy: Nullable.t<string>, blockingByList: Nullable.t<unknown>}
@get external associated: Profile.view => Nullable.t<associated> = "associated"
@get external viewer: Profile.view => Nullable.t<viewer> = "viewer"

let chatPrefs = profile =>
  profile
  ->associated
  ->Nullable.toOption
  ->Option.flatMap(associated => associated.chat->Nullable.toOption)

let followedBy = profile =>
  profile
  ->viewer
  ->Nullable.toOption
  ->Option.map(v => JsValue.isTruthy(v.followedBy))
  ->Option.getOr(false)

let canBeMessaged = profile => {
  let allow = switch chatPrefs(profile) {
  | Some(chat) => chat.allowIncoming
  | _ => Nullable.undefined
  }
  switch allow {
  | Nullable.Value("none") => false
  | Nullable.Value("all") => true
  | Nullable.Value("following") | Nullable.Undefined => followedBy(profile)
  | _ => false
  }
}

let canBeAddedToGroup = profile =>
  if (
    BlockedAndMuted.isBlockedOrBlocking(profile) ||
    profile
    ->viewer
    ->Nullable.toOption
    ->Option.map(v => JsValue.isTruthy(v.blockingByList))
    ->Option.getOr(false)
  ) {
    false
  } else {
    let allow = switch chatPrefs(profile) {
    | Some(chat) => chat.allowGroupInvites
    | _ => Nullable.undefined
    }
    switch allow {
    | Nullable.Value("none") => false
    | Nullable.Value("all") => true
    | Nullable.Value("following") => followedBy(profile)
    | Nullable.Undefined => canBeMessaged(profile)
    | _ => false
    }
  }

/** Unset group preferences inherit the general chat preference, then following. */
let resolveAllowGroupInvites = chat =>
  switch chat {
  | Nullable.Value(chat) =>
    switch chat.allowGroupInvites {
    | Nullable.Value(allow) => allow
    | _ => chat.allowIncoming->Nullable.toOption->Option.getOr("following")
    }
  | _ => "following"
  }

let localDateString = date => {
  let mm = date->Date.getMonth
  let dd = date->Date.getDate
  let yyyy = date->Date.getFullYear
  `${Int.toString(yyyy)}-${Int.toString(mm)}-${Int.toString(dd)}`
}

let hasAlreadyReacted = (message: Dm.message, myDid, emoji) =>
  switch message.reactions {
  | Nullable.Value(reactions) =>
    reactions
    ->Array.find(reaction => reaction.value == emoji && Some(reaction.sender.did) === myDid)
    ->Option.isSome
  | _ => false
  }

type relatedProfiles = Map.t<string, Profile.view>

let filterBlockedReactions = (reactions, relatedProfiles: relatedProfiles) =>
  switch reactions {
  | Nullable.Value(reactions) =>
    reactions->Array.filter((reaction: Dm.reaction) =>
      switch relatedProfiles->Map.get(reaction.sender.did) {
      | Some(profile) if JsValue.isTruthy(profile) => !BlockedAndMuted.isBlockedOrBlocking(profile)
      | _ => true
      }
    )
  | _ => []
  }

@module("#/lib/constants") external reactionLimit: int = "EMOJI_REACTION_LIMIT"

let hasReachedReactionLimit = (message: Dm.message, myDid) =>
  switch message.reactions {
  | Nullable.Value(reactions) =>
    reactions->Array.filter(reaction => Some(reaction.sender.did) === myDid)->Array.length >=
      reactionLimit
  | _ => false
  }

type convoKind = [#group | #direct]

type convoWithDetails = {
  view: Dm.convo,
  kind: convoKind,
  details: unknown,
  primaryMember: option<Profile.view>,
  members: array<Profile.view>,
}

@get external groupDetails: convoWithDetails => Dm.groupDetails = "details"
@get external requiredPrimary: convoWithDetails => Profile.view = "primaryMember"
type convoState = {status: string, convo: Nullable.t<convoWithDetails>}

type reactionInput = {
  convoState: convoState,
  primaryMember: Nullable.t<Profile.view>,
  moderationOpts: Nullable.t<Profile.options>,
}

type alert = {@as("type") kind: string}
@get external blocked: Profile.decision => bool = "blocked"
@get external alerts: Profile.ui => array<alert> = "alerts"
@module("#/state/messages/convo/types") @scope("ConvoStatus") external disabled: string = "Disabled"

let isLocked = convo => {
  let lockStatus = (convo->groupDetails).lockStatus
  lockStatus == "locked" || lockStatus == "locked-permanently"
}

let canReact = (props: reactionInput) =>
  if props.convoState.status == disabled {
    false
  } else {
    switch props.convoState.convo {
    | Nullable.Value(convo) =>
      if convo.kind == #group && isLocked(convo) {
        false
      } else {
        switch (props.primaryMember, props.moderationOpts) {
        | (Nullable.Value(primaryMember), Nullable.Value(opts))
          if JsValue.isTruthy(primaryMember) && JsValue.isTruthy(opts) =>
          let moderation = Profile.moderate(primaryMember, opts)
          convo.kind == #direct
            ? !(moderation->blocked)
            : !(
                moderation
                ->Profile.ui("profileView")
                ->alerts
                ->Array.some(alert => alert.kind == "blocking")
              )
        | _ => true
        }
      }
    | _ => true
    }
  }

@get external memberKind: Profile.view => unknown = "kind"
@module("#/logger") @scope("logger") external warn: string => unit = "warn"
@val @scope("JSON") external stringify: unknown => option<string> = "stringify"
type ownerScan = Invalid | Valid(option<Profile.view>)

/** Keep SDK member objects and the original members array; reject unknown group member kinds. */
let parseConvoView = (view: Dm.convo, ownDid) =>
  switch Lex.asType(Dm.groupConvo, view.kind) {
  | Nullable.Value(details) =>
    let iterator = view.members->Array.values
    let rec findOwner = owner =>
      switch iterator->IteratorObject.next {
      | Iterator.Return(_) => Valid(owner)
      | Iterator.Yield({value: member}) =>
        switch Lex.asType(Dm.groupConvoMember, member->memberKind) {
        | Nullable.Value(kind) => findOwner(kind.role == "owner" ? Some(member) : owner)
        | _ =>
          warn("Expected a GroupConvoMember, got an unknown kind of member")
          Invalid
        }
      }
    switch findOwner(None) {
    | Invalid => Null.null
    | Valid(owner) =>
      Null.make({
        view,
        kind: #group,
        details: JsValue.toUnknown(details),
        primaryMember: owner,
        members: view.members,
      })
    }
  | _ =>
    switch Lex.asType(Dm.directConvo, view.kind) {
    | Nullable.Value(details) =>
      switch view.members->Array.find(member => Some(member->Profile.did) !== ownDid) {
      | Some(other) =>
        Null.make({view, kind: #direct, details, primaryMember: Some(other), members: view.members})
      | None =>
        warn("No other user found in direct convo")
        Null.null
      }
    | _ =>
      warn("Unknown convo kind: " ++ stringify(view.kind)->Option.getOr("undefined"))
      Null.null
    }
  }

type reportSubject = {
  view?: [#convo],
  convoId: string,
  did?: string,
  message?: Dm.message,
}

/** A group report targets its owner; a direct report prefers its last non-self message. */
let getConvoReportSubject = (convo: convoWithDetails, ownDid) =>
  if convo.kind == #group {
    switch convo.primaryMember {
    | Some(member) if JsValue.isTruthy(member) =>
      Null.make({convoId: convo.view.id, did: member->Profile.did})
    | _ => Null.null
    }
  } else {
    switch Lex.asType(Dm.messageView, convo.view.lastMessage) {
    | Nullable.Value(message) if GetMessageInfo.senderDid(message.sender) !== ownDid =>
      Null.make({view: #convo, convoId: convo.view.id, message})
    | _ => Null.make({convoId: convo.view.id, did: convo->requiredPrimary->Profile.did})
    }
  }
