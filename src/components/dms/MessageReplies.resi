let \"MESSAGE_HIGHLIGHT_DURATION_MS": int
type highlightedMessage = {id: string, key: float}

type context = {
  replyTo: Null.t<DmLexicon.message>,
  setReply: DmLexicon.message => unit,
  clearReply: unit => unit,
  scrollToMessage: string => unit,
  highlightedMessage: Null.t<highlightedMessage>,
}

type props = {
  children: React.element,
  scrollToMessage: string => bool,
}

let useMessageReplies: unit => context
let \"MessageRepliesProvider": React.component<props>

let make: React.component<props>
