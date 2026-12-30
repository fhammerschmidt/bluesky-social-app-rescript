type schema<'a> = RescriptAtproto.LexiconSchema.schema<'a, 'a>
let isType: (schema<'a>, 'b) => bool
let matches: (schema<'a>, 'b) => bool
let asType: (schema<'a>, 'b) => Nullable.t<'a>
let asMatch: (schema<'a>, 'b) => Nullable.t<'a>
type validationOptions = RescriptAtproto.LexiconSchema.options
let asMatchWithOptions: (schema<'a>, 'b, validationOptions) => Nullable.t<'a>
let findType: (schema<'a>, array<'b>) => Nullable.t<'a>
type facetLink = {uri: RescriptAtproto.Identifiers.uriString}
type facetMention = {did: option<string>}
let link: schema<facetLink>
let mention: schema<facetMention>
type recordEmbed
type viewEmbed
@get external postEmbedOption: RescriptAtproto.PostView.t => option<viewEmbed> = "embed"
@get external viewThumbnail: viewEmbed => Nullable.t<string> = "thumbnail"
type labelSet
type webAspectRatio = {width: Nullable.t<float>, height: Nullable.t<float>}

type mediaItem = {
  alt: option<string>,
  thumb: Nullable.t<string>,
  thumbnail: Nullable.t<string>,
  aspectRatio: Nullable.t<webAspectRatio>,
}

type imagesMedia = {images: array<mediaItem>}
type galleryMedia = {items: array<mediaItem>}
type recordWithMedia = {media: Nullable.t<recordEmbed>}
type viewWithMedia = {media: Nullable.t<viewEmbed>}
type label = {val: string}
type selfLabels = {@as("$type") tag?: string, values: array<label>}
let images: schema<imagesMedia>
let imagesView: schema<imagesMedia>
let gallery: schema<galleryMedia>
let galleryView: schema<galleryMedia>
let galleryViewImage: schema<mediaItem>
let recordWithMedia: schema<recordWithMedia>
let recordWithMediaView: schema<viewWithMedia>
let video: schema<recordEmbed>
let externalEmbed: schema<recordEmbed>
let selfLabels: schema<selfLabels>

type externalGalleryImage = {alt: Nullable.t<string>}
let externalGalleryViewImage: schema<externalGalleryImage>

let videoView: schema<viewEmbed>
let typedVideoView: schema<RescriptAtproto.VideoView.t>

type starterPackRecord = {
  name: string,
  description: Nullable.t<string>,
  list: string,
  feeds: Nullable.t<array<unknown>>,
  createdAt: string,
}

let starterPack: schema<starterPackRecord>
@set external setLabelValues: (selfLabels, array<label>) => unit = "values"

type liveStatusRecord = {
  @as("$type") tag: string,
  status: string,
  embed?: unknown,
  durationMinutes?: float,
  createdAt: string,
}

type externalStatusEmbed = {@as("external") externalData: {uri: string}}
let liveStatusRecord: schema<liveStatusRecord>
let externalStatusEmbed: schema<externalStatusEmbed>
let externalStatusEmbedView: schema<externalStatusEmbed>

type shareExternalView = {@as("external") externalData: PostModeration.externalView}
type quoteEnvelope = {record: unknown}
type quoteWithMedia = {record: quoteEnvelope, media: unknown}
type quotedRecord
@get external quotedAuthor: quotedRecord => ProfileModeration.view = "author"
@get external quoteValue: quotedRecord => unknown = "value"
@get @return(nullable) external quoteEmbeds: quotedRecord => option<array<unknown>> = "embeds"
let shareExternalView: schema<shareExternalView>
let quoteEnvelope: schema<quoteEnvelope>
let quoteWithMedia: schema<quoteWithMedia>
let quotedRecord: schema<quotedRecord>

let generatorView: schema<RescriptAtproto.FeedView.t>

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external starterPackView: schema<RescriptAtproto.StarterPackView.t<ProfileModeration.view>> =
  "starterPackView"

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external starterPackViewBasic: schema<RescriptAtproto.StarterPackView.t<ProfileModeration.view>> =
  "starterPackViewBasic"

let tag: schema<SdkRichText.tag>

type parseResult<'a> = RescriptAtproto.LexiconSchema.parseResult<'a>
let safeParse: (schema<'a>, 'b) => parseResult<'a>

@module("#/lexicons") @scope(("app", "bsky", "actor", "defs"))
external profileViewBasic: schema<ProfileModeration.view> = "profileViewBasic"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external postView: schema<RescriptAtproto.PostView.t> = "postView"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external blockedPost: schema<RescriptAtproto.PostView.unavailable> = "blockedPost"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external notFoundPost: schema<RescriptAtproto.PostView.unavailable> = "notFoundPost"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external feedPostRecord: schema<RescriptAtproto.PostRecord.t<unknown>> = "post"

@module("#/lexicons") @scope(("app", "bsky", "actor", "defs"))
external profileView: schema<ProfileModeration.view> = "profileView"

@module("#/lexicons") @scope(("app", "bsky", "actor", "defs"))
external profileViewDetailed: schema<ProfileModeration.view> = "profileViewDetailed"

@module("#/lexicons") @scope(("app", "bsky", "actor", "defs"))
external statusView: schema<SdkModeration.statusView> = "statusView"

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external listView: schema<RescriptAtproto.Graph.listView> = "listView"

type profileLinkRef = {uri: string, cid: string}

@module("#/lexicons") @scope(("app", "bsky", "actor", "defs"))
external profileLinkView: schema<profileLinkRef> = "profileLinkView"

@module("#/lexicons") @scope(("com", "atproto", "repo", "strongRef"))
external strongRef: schema<SdkModeration.strongRef> = "main"

type externalViewWithRefs = {associatedRefs: Nullable.t<array<SdkModeration.strongRef>>}

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external articleExternalView: schema<externalViewWithRefs> = "viewArticle"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external galleryExternalView: schema<externalViewWithRefs> = "viewGallery"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external feedPostRecordWithFacets: schema<RescriptAtproto.PostRecord.t<SdkRichText.facet>> = "post"
