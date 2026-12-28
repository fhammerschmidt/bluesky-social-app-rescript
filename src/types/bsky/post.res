module Lex = LexiconBindings
// Preserve the original raw view after the matching schema predicate.
external narrowedView: 'a => 'b = "%identity"

type postRecord
type postNotFound
type postBlocked
type postDetached
type generatorView
type listView
type labelerView
type starterPackView

type aspectRatio = {width: float, height: float}

type viewImage = {
  thumb: string,
  fullsize: string,
  alt: string,
  aspectRatio: Nullable.t<aspectRatio>,
}

type imagesView = {images: array<viewImage>}
type galleryItem

type galleryImage = {
  thumbnail: string,
  fullsize: string,
  alt: string,
  aspectRatio: Nullable.t<aspectRatio>,
}

type galleryView = {items: array<galleryItem>}
type externalContent = {uri: string, title: string, description: string, thumb: option<string>}
type externalView = {@as("external") external_: externalContent}
type videoView = {thumbnail: option<string>, alt: option<string>, presentation: option<string>}
@get @return(nullable) external videoAlt: videoView => option<string> = "alt"
type recordView = {record: unknown}
type recordWithMediaView = {record: recordView, media: Lex.viewEmbed}

@tag("type")
type rec embed =
  | @as("post") Post({view: postRecord})
  | @as("post_not_found") PostNotFound({view: postNotFound})
  | @as("post_blocked") PostBlocked({view: postBlocked})
  | @as("post_detached") PostDetached({view: postDetached})
  | @as("feed") Feed({view: generatorView})
  | @as("list") List({view: listView})
  | @as("labeler") Labeler({view: labelerView})
  | @as("starter_pack") StarterPack({view: starterPackView})
  | @as("images") Images({view: imagesView})
  | @as("gallery") Gallery({view: galleryView})
  | @as("link") Link({view: externalView})
  | @as("video") Video({view: videoView})
  | @as("post_with_media") PostWithMedia({view: embed, media: embed})
  | @as("unknown") Unknown({view: Null.t<Lex.viewEmbed>})

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external postSchema: Lex.schema<postRecord> = "viewRecord"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external postNotFoundSchema: Lex.schema<postNotFound> = "viewNotFound"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external postBlockedSchema: Lex.schema<postBlocked> = "viewBlocked"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external postDetachedSchema: Lex.schema<postDetached> = "viewDetached"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external generatorSchema: Lex.schema<generatorView> = "generatorView"

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external listSchema: Lex.schema<listView> = "listView"

@module("#/lexicons") @scope(("app", "bsky", "labeler", "defs"))
external labelerSchema: Lex.schema<labelerView> = "labelerView"

@module("#/lexicons") @scope(("app", "bsky", "graph", "defs"))
external starterPackSchema: Lex.schema<starterPackView> = "starterPackViewBasic"

@module("#/lexicons") @scope(("app", "bsky", "embed", "images"))
external imagesSchema: Lex.schema<imagesView> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "gallery"))
external gallerySchema: Lex.schema<galleryView> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "gallery"))
external galleryImageSchema: Lex.schema<galleryImage> = "viewImage"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external externalSchema: Lex.schema<externalView> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "video"))
external videoSchema: Lex.schema<videoView> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external recordSchema: Lex.schema<recordView> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "recordWithMedia"))
external recordWithMediaSchema: Lex.schema<recordWithMediaView> = "view"

let asGalleryImage = item => Lex.asType(galleryImageSchema, item)

@send
external filterGalleryImages: (array<galleryItem>, galleryItem => bool) => array<galleryImage> =
  "filter"

let galleryImages = items =>
  filterGalleryImages(items, item => Lex.isType(galleryImageSchema, item))

let parseEmbedRecordView = ({record}: recordView) =>
  if Lex.isType(postSchema, record) {
    Post({view: narrowedView(record)})
  } else if Lex.isType(postNotFoundSchema, record) {
    PostNotFound({view: narrowedView(record)})
  } else if Lex.isType(postBlockedSchema, record) {
    PostBlocked({view: narrowedView(record)})
  } else if Lex.isType(postDetachedSchema, record) {
    PostDetached({view: narrowedView(record)})
  } else if Lex.isType(generatorSchema, record) {
    Feed({view: narrowedView(record)})
  } else if Lex.isType(listSchema, record) {
    List({view: narrowedView(record)})
  } else if Lex.isType(labelerSchema, record) {
    Labeler({view: narrowedView(record)})
  } else if Lex.isType(starterPackSchema, record) {
    StarterPack({view: narrowedView(record)})
  } else {
    Unknown({view: Null.null})
  }

let rec parseEmbed: 'a. 'a => embed = value =>
  if Lex.isType(imagesSchema, value) {
    Images({view: narrowedView(value)})
  } else if Lex.isType(gallerySchema, value) {
    Gallery({view: narrowedView(value)})
  } else if Lex.isType(externalSchema, value) {
    Link({view: narrowedView(value)})
  } else if Lex.isType(videoSchema, value) {
    Video({view: narrowedView(value)})
  } else if Lex.isType(recordSchema, value) {
    parseEmbedRecordView(narrowedView(value))
  } else if Lex.isType(recordWithMediaSchema, value) {
    let view: recordWithMediaView = narrowedView(value)
    PostWithMedia({view: parseEmbedRecordView(view.record), media: parseEmbed(view.media)})
  } else {
    Unknown({view: Null.null})
  }

// Only call this raw view getter for the non-recursive, known-view cases.
@get external rawView: embed => Nullable.t<Lex.viewEmbed> = "view"

let nestedView = value =>
  switch value {
  | PostWithMedia(_) | Unknown(_) => Nullable.null
  | _ => rawView(value)
  }

// Keep the actual foreign aspect-ratio reads and only observe height when
// the optional ratio is present, as in the original image views.
@get external aspectRatioValue: viewImage => aspectRatio = "aspectRatio"

let aspectRatioIfPositiveHeight = (image: viewImage) =>
  if JsValue.isTruthy(image.aspectRatio) && aspectRatioValue(image).height > 0. {
    Some(aspectRatioValue(image).width / aspectRatioValue(image).height)
  } else {
    None
  }
