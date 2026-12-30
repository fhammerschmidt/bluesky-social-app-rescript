type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type commonProps = {
  moderation?: ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: NativeStyle.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
}

type embedProps = {embed?: unknown, ...commonProps}

type viewContexts = {
  @as("ThreadHighlighted") highlighted: viewContext,
  @as("Feed") feed: viewContext,
  @as("ChatMessage") chatMessage: viewContext,
}

let \"PostEmbedViewContext": viewContexts = {
  highlighted: #ThreadHighlighted,
  feed: #Feed,
  chatMessage: #ChatMessage,
}
