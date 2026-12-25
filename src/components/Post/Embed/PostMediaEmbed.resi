type props = {
  embed: Post.embed,
  moderation?: ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: NativeStyle.t,
  viewContext?: [#ThreadHighlighted | #Feed | #ChatMessage],
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
}

let \"MediaEmbed": React.component<props>
let make: React.component<props>
