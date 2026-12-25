type props = {
  embed: Post.embed,
  moderation?: Bindings.ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: Bindings.NativeStyle.t,
  viewContext?: [#ThreadHighlighted | #Feed | #ChatMessage],
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
}

let \"MediaEmbed": React.component<props>
let make: React.component<props>
