type embed = LexiconBindings.viewEmbed
type post = RescriptAtproto.PostView.t
type detachedInput = {uri: string}
type recordInput = {post: post}
type withMediaInput = {post: post, quote: post}

@tag("detached")
type maybeInput =
  | @as(false) Attached({post: post, quote: post, quoteUri: Nullable.t<string>})
  | @as(true) Detached({post: post, quote: Nullable.t<post>, quoteUri: string})

type infoInput = {viewerDid: string, post: post}

type quoteEmbed = {
  embed: embed,
  uri: RescriptAtproto.AtUri.uriString,
  isOwnedByViewer: bool,
  isDetached: bool,
}

let createEmbedViewDetachedRecord: detachedInput => embed
let createEmbedViewRecordFromPost: post => Post.postRecord
let createEmbedRecordView: recordInput => embed
let createEmbedRecordWithMediaView: withMediaInput => Nullable.t<embed>
let createMaybeDetachedQuoteEmbed: maybeInput => Nullable.t<embed>
let getMaybeDetachedQuoteEmbed: infoInput => Nullable.t<quoteEmbed>
