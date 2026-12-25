@tag("type")
type imageEmbed =
  | @as("gallery") Gallery({view: Post.galleryView})
  | @as("images") Images({view: Post.imagesView})

type post = {uri: string, author: ProfileModeration.view}
type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type props = {
  embed: imageEmbed,
  moderation?: ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: NativeStyle.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: post,
  feedDescriptor?: string,
}

let \"ImageEmbed": React.component<props>
let make: React.component<props>
