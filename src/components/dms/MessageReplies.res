module Timer = Bindings.Timer

let \"MESSAGE_HIGHLIGHT_DURATION_MS" = 1500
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

let context = React.createContext(Null.null)

@module("react")
external useNullState: Null.t<'a> => (Null.t<'a>, Null.t<'a> => unit) = "useState"

let useMessageReplies = () =>
  switch React.useContext(context) {
  | Null.Value(ctx) => ctx
  | Null.Null =>
    JsError.throwWithMessage("useMessageReplies must be used within a MessageRepliesProvider")
  }

let \"MessageRepliesProvider" = (props: props) => {
  let scrollToMessageRaw = props.scrollToMessage
  let (replyTo, setReplyTo) = useNullState(Null.null)
  let (highlightedMessage, setHighlightedMessage) = useNullState(Null.null)
  let highlightKey = React.useRef(0.0)
  let clearHighlightTimeout = React.useRef(Null.null)

  let setReply = React.useCallback0(message => setReplyTo(Null.make(message)))
  let clearReply = React.useCallback0(() => setReplyTo(Null.null))

  let cancelTimeout = () =>
    switch clearHighlightTimeout.current {
    | Null.Value(id) if Bindings.JsValue.isTruthy(id) => Timer.clearTimeout(id)
    | _ => ()
    }

  let scrollToMessage = React.useCallback1(messageId => {
    let didScroll = scrollToMessageRaw(messageId)
    if didScroll {
      highlightKey.current = highlightKey.current +. 1.0
      setHighlightedMessage(Null.make({id: messageId, key: highlightKey.current}))
      cancelTimeout()
      clearHighlightTimeout.current = Null.make(
        Timer.setTimeout(
          () => setHighlightedMessage(Null.null),
          Int.toFloat(\"MESSAGE_HIGHLIGHT_DURATION_MS"),
        ),
      )
    }
  }, [scrollToMessageRaw])

  React.useEffect0(() => Some(() => cancelTimeout()))

  let ctx = React.useMemo5(() => {
    replyTo,
    setReply,
    clearReply,
    scrollToMessage,
    highlightedMessage,
  }, (replyTo, setReply, clearReply, scrollToMessage, highlightedMessage))

  React.jsx(context->React.Context.provider, {value: Null.make(ctx), children: props.children})
}

let \"MessageRepliesProvider" = React.component(\"MessageRepliesProvider")
