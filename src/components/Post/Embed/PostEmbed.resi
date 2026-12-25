type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type embedProps = {
  embed?: unknown,
  moderation?: Bindings.ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: Bindings.NativeStyle.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
}

type quoteProps = {
  embed: PostEmbedUi.quote,
  moderation?: Bindings.ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: Bindings.NativeStyle.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
  linkDisabled?: bool,
}

type detachedEmbed = {view: Post.postDetached}
type detachedProps = {embed: detachedEmbed}

type viewContexts = {
  @as("ThreadHighlighted") highlighted: viewContext,
  @as("Feed") feed: viewContext,
  @as("ChatMessage") chatMessage: viewContext,
}

let \"Embed": React.component<embedProps>
let make: React.component<embedProps>
let \"QuoteEmbed": React.component<quoteProps>
let \"PostDetachedEmbed": React.component<detachedProps>
let \"PostEmbedViewContext": viewContexts
