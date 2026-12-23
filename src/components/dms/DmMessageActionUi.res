module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

type panGesture = Bindings.GestureHandler.panGesture

type menuProps = {
  message: DmLexicon.message,
  senderProfile: option<Profile.view>,
  moderationOpts: Nullable.t<Profile.options>,
  children: DmEmojiUi.triggerChild => React.element,
  swipeGesture?: panGesture,
}

type wrapperProps = {
  message: DmLexicon.message,
  isFromSelf: bool,
  senderProfile: option<Profile.view>,
  moderationOpts: Nullable.t<Profile.options>,
  children: React.element,
}

@module("#/state/messages/convo")
external useConvoActive: unit => Util.convoState = "useConvoActive"

// useConvoActive guarantees the active conversation and native mutation methods.
@get external activeDetails: Util.convoState => Util.convoWithDetails = "convo"

@module("#/state/cache/profile-shadow")
external useMaybeProfileShadow: option<Profile.view> => Nullable.t<Profile.view> =
  "useMaybeProfileShadow"

@send external addReaction: (Util.convoState, string, string) => promise<unknown> = "addReaction"

@send
external removeReaction: (Util.convoState, string, string) => promise<unknown> = "removeReaction"

@get external messageId: DmLexicon.message => string = "id"
// The catch callback ignores the original raw JS rejection, just as the TS
// callback did. Passing the handler directly avoids wrapping or rethrowing it.
@send external catchReaction: (promise<unknown>, unit => unit) => promise<unknown> = "catch"
@module("#/components/Toast") external toast: string => unit = "show"
type toastOptions = {@as("type") kind: [#info | #error | #success]}
@module("#/components/Toast") external toastWithOptions: (string, toastOptions) => unit = "show"
type labeledLimit = {@as("EMOJI_REACTION_LIMIT") limit: float}
@module("#/lib/constants") external emojiReactionLimit: float = "EMOJI_REACTION_LIMIT"

@module("@lingui/core/macro")
external pluralLimit: (labeledLimit, Lingui.pluralOptions) => string = "plural"

let accountDid = (account: Nullable.t<DmEmojiUi.account>) =>
  account->Nullable.toOption->Option.map(account => account.did)

let alreadyReacted = (message: DmLexicon.message, did, emoji) =>
  message.reactions
  ->Nullable.toOption
  ->Option.flatMap(reactions =>
    reactions->Array.find(reaction => reaction.value === emoji && Some(reaction.sender.did) === did)
  )
  ->Option.isSome

let useReactionsAvailable = (convo, moderationOpts) => {
  let primaryMember = useMaybeProfileShadow((convo->activeDetails).primaryMember)
  Util.canReact({convoState: convo, primaryMember, moderationOpts})
}

@send external openNativeMenu: (BadgeUi.dialogControl, [#full]) => unit = "open"
@get external isOpen: BadgeUi.dialogControl => bool = "isOpen"
