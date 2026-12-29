// The app's generated lexicons and the existing validators. A typed schema
// controls the only narrowing boundary; a successful predicate is required.
type schema<'a>
@module("#/types/bsky") external isType: (schema<'a>, 'b) => bool = "isType"
@module("#/types/bsky") external matches: (schema<'a>, 'b) => bool = "matches"
type validationOptions = {strict: bool}

@module("#/types/bsky")
external matchesWithOptions: (schema<'a>, 'b, validationOptions) => bool = "matches"

external narrowed: 'a => 'b = "%identity"

let asType = (schema: schema<'a>, value): Nullable.t<'a> =>
  isType(schema, value) ? Nullable.make(narrowed(value)) : Nullable.undefined

let asMatch = (schema: schema<'a>, value): Nullable.t<'a> =>
  matches(schema, value) ? Nullable.make(narrowed(value)) : Nullable.undefined

let asMatchWithOptions = (schema: schema<'a>, value, options): Nullable.t<'a> =>
  matchesWithOptions(schema, value, options) ? Nullable.make(narrowed(value)) : Nullable.undefined

@send external findRaw: (array<'b>, 'b => bool) => Nullable.t<'b> = "find"

let findType = (schema: schema<'a>, values): Nullable.t<'a> =>
  switch values->findRaw(value => isType(schema, value)) {
  | Nullable.Value(value) => Nullable.make(narrowed(value))
  | _ => Nullable.undefined
  }

type facetLink = {uri: RescriptAtproto.Identifiers.uriString}
type facetMention = {did: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "richtext", "facet"))
external link: schema<facetLink> = "link"

@module("#/lexicons") @scope(("app", "bsky", "richtext", "facet"))
external mention: schema<facetMention> = "mention"

// Open lexicon unions: keep the original object when not matched, and preserve
// unknown fields with native record spread when transforming matched media.
type recordEmbed
type viewEmbed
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

@module("#/lexicons") @scope(("app", "bsky", "embed"))
external images: schema<imagesMedia> = "images"

@module("#/lexicons") @scope(("app", "bsky", "embed", "images"))
external imagesView: schema<imagesMedia> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed"))
external gallery: schema<galleryMedia> = "gallery"

@module("#/lexicons") @scope(("app", "bsky", "embed", "gallery"))
external galleryView: schema<galleryMedia> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "gallery"))
external galleryViewImage: schema<mediaItem> = "viewImage"

@module("#/lexicons") @scope(("app", "bsky", "embed"))
external recordWithMedia: schema<recordWithMedia> = "recordWithMedia"

@module("#/lexicons") @scope(("app", "bsky", "embed", "recordWithMedia"))
external recordWithMediaView: schema<viewWithMedia> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed")) external video: schema<recordEmbed> = "video"

@module("#/lexicons") @scope(("app", "bsky", "embed"))
external externalEmbed: schema<recordEmbed> = "external"

@module("#/lexicons") @scope(("com", "atproto", "label", "defs"))
external selfLabels: schema<selfLabels> = "selfLabels"

type externalGalleryImage = {alt: Nullable.t<string>}

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external externalGalleryViewImage: schema<externalGalleryImage> = "viewGalleryImage"

@module("#/lexicons") @scope(("app", "bsky", "embed", "video"))
external videoView: schema<viewEmbed> = "view"

type starterPackRecord = {
  name: string,
  description: Nullable.t<string>,
  list: string,
  feeds: Nullable.t<array<unknown>>,
  createdAt: string,
}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external starterPack: schema<starterPackRecord> = "starterpack"

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external starterPackView: schema<RescriptAtproto.StarterPackView.t<ProfileModeration.view>> =
  "starterPackView"

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external starterPackViewBasic: schema<RescriptAtproto.StarterPackView.t<ProfileModeration.view>> =
  "starterPackViewBasic"

@set external setLabelValues: (selfLabels, array<label>) => unit = "values"

// Live status records retain the original schema-validated raw object.
type liveStatusRecord = {
  @as("$type") tag: string,
  status: string,
  embed?: unknown,
  durationMinutes?: float,
  createdAt: string,
}

type externalStatusEmbed = {@as("external") externalData: {uri: string}}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external liveStatusRecord: schema<liveStatusRecord> = "status"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external externalStatusEmbed: schema<externalStatusEmbed> = "main"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external externalStatusEmbedView: schema<externalStatusEmbed> = "view"

type shareExternalView = {@as("external") externalData: PostModeration.externalView}
type quoteEnvelope = {record: unknown}
type quoteWithMedia = {record: quoteEnvelope, media: unknown}
type quotedRecord
@get external quoteValue: quotedRecord => unknown = "value"
@get @return(nullable) external quoteEmbeds: quotedRecord => option<array<unknown>> = "embeds"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external shareExternalView: schema<shareExternalView> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external quoteEnvelope: schema<quoteEnvelope> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "recordWithMedia"))
external quoteWithMedia: schema<quoteWithMedia> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external quotedRecord: schema<quotedRecord> = "viewRecord"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external generatorView: schema<RescriptAtproto.FeedView.t> = "generatorView"

@module("#/lexicons") @scope(("app", "bsky", "richtext", "facet"))
external tag: schema<SdkRichText.tag> = "tag"

@get external quotedAuthor: quotedRecord => ProfileModeration.view = "author"

@tag("success")
type parseResult<'a> =
  | @as(true) Valid({value: 'a})
  | @as(false) Invalid({})

@module("#/types/bsky")
external safeParse: (schema<'a>, 'b) => parseResult<'a> = "safeParse"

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

@module("#/lexicons") @scope(("app", "bsky", "embed", "video"))
external typedVideoView: schema<RescriptAtproto.VideoView.t> = "view"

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

// The same SDK post schema validates the real RichText facet representation.
@module("#/lexicons") @scope(("app", "bsky", "feed"))
external feedPostRecordWithFacets: schema<RescriptAtproto.PostRecord.t<SdkRichText.facet>> = "post"
