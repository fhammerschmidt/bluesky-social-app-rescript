type colors = {
  background: string,
  text: string,
  muted: string,
  hairline: string,
  link: string,
  outline: string,
}

type dimensions = {width: float, height: float}

type photo = {
  thumb: string,
  fullsize: string,
  alt: string,
  aspectRatio: Nullable.t<dimensions>,
}

type quoted = {
  author: ProfileModeration.view,
  richText: SdkRichText.t,
  numbering: Const.numbering,
  view: RescriptAtproto.PostView.t,
}

type unavailable = [#deleted | #blocked | #removed]
type embedResult = {media?: unknown, quoted?: quoted, unavailable?: unavailable}
let videoAspect: LexiconBindings.viewEmbed => Nullable.t<dimensions>
let videoThumb: LexiconBindings.viewEmbed => Nullable.t<string>
let videoPresentation: LexiconBindings.viewEmbed => Nullable.t<string>
let externalLink: LexiconBindings.shareExternalView => PostEmbedUi.link
let linkThumb: PostEmbedUi.link => Nullable.t<string>
let getStoryPhotos: unknown => Nullable.t<array<photo>>
let getStoryEmbed: RescriptAtproto.PostView.t => embedResult
let getImageUrls: RescriptAtproto.PostView.t => array<string>
let usePrefetchedImages: RescriptAtproto.PostView.t => bool

let mediaValue: embedResult => unknown
let quotedValue: embedResult => Nullable.t<quoted>
let unavailableValue: embedResult => Nullable.t<unavailable>
