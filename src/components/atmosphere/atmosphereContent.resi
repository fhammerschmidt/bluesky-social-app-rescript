type articleView = PublicationUtils.articleView
type publicationView = PublicationUtils.publication

type galleryView = {
  items: array<unknown>,
  associatedProfiles: Nullable.t<array<ProfileModeration.view>>,
}

type galleryImage = LexiconBindings.externalGalleryImage
type livestreamView

@tag("type")
type content =
  | @as("article") Article({view: articleView})
  | @as("publication") Publication({view: publicationView})
  | @as("gallery") Gallery({view: galleryView})
  | @as("livestream") Livestream({view: livestreamView})

@tag("type")
type postContent =
  | @as("article") PostArticle({view: articleView})
  | @as("publication") PostPublication({view: publicationView})
  | @as("gallery") PostGallery({view: galleryView})

type collections = {article: string, publication: string, gallery: string, livestream: string}
let \"ATMOSPHERE_CONTENT_COLLECTIONS": collections
let profileSchema: LexiconBindings.schema<ProfileModeration.view>
let articleSchema: LexiconBindings.schema<articleView>
let publicationSchema: LexiconBindings.schema<publicationView>
let gallerySchema: LexiconBindings.schema<galleryView>

let getAssociatedProfile: Nullable.t<array<ProfileModeration.view>> => option<
  ProfileModeration.view,
>

let getProfileName: (ProfileModeration.view, option<ProfileModeration.options>) => string

let getProfileBanner: ProfileModeration.view => option<string>
let getGalleryImages: galleryView => array<galleryImage>
let getGalleryImage: galleryView => option<galleryImage>

@get external articleUri: articleView => string = "uri"
@get external articleTitle: articleView => string = "title"
@get @return(nullable) external articleProviderId: articleView => option<string> = "providerId"
@get external publicationUri: publicationView => string = "uri"

@get @return(nullable)
external publicationProviderId: publicationView => option<string> = "providerId"

@get external galleryUri: galleryView => string = "uri"
@get external galleryTitle: galleryView => string = "title"
@get external galleryDescription: galleryView => string = "description"
@get @return(nullable) external galleryPhotoCount: galleryView => option<float> = "photoCount"
@get @return(nullable) external galleryProviderId: galleryView => option<string> = "providerId"

@get
external galleryRefs: galleryView => Nullable.t<array<PublicationUtils.strongRef>> =
  "associatedRefs"

@get external galleryImageThumbnail: galleryImage => string = "thumbnail"
