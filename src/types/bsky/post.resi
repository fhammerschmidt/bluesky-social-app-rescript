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
type recordWithMediaView = {record: recordView, media: LexiconBindings.viewEmbed}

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
  | @as("unknown") Unknown({view: Null.t<LexiconBindings.viewEmbed>})

let parseEmbedRecordView: recordView => embed
let parseEmbed: 'a => embed
let asGalleryImage: galleryItem => Nullable.t<galleryImage>
let galleryImages: array<galleryItem> => array<galleryImage>
let nestedView: embed => Nullable.t<LexiconBindings.viewEmbed>
let aspectRatioIfPositiveHeight: viewImage => option<float>

let recordWithMediaSchema: LexiconBindings.schema<recordWithMediaView>

let externalSchema: LexiconBindings.schema<externalView>
let recordSchema: LexiconBindings.schema<recordView>
