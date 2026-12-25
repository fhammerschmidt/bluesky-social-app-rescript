type articleView = PublicationUtils.articleView
type publicationView

type galleryView = {
  items: array<unknown>,
  associatedProfiles: Nullable.t<array<Bindings.ProfileModeration.view>>,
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
let profileSchema: LexiconBindings.schema<Bindings.ProfileModeration.view>
let articleSchema: LexiconBindings.schema<articleView>
let publicationSchema: LexiconBindings.schema<publicationView>
let gallerySchema: LexiconBindings.schema<galleryView>

let getAssociatedProfile: Nullable.t<array<Bindings.ProfileModeration.view>> => option<
  Bindings.ProfileModeration.view,
>

let getProfileName: (
  Bindings.ProfileModeration.view,
  option<Bindings.ProfileModeration.options>,
) => string

let getProfileBanner: Bindings.ProfileModeration.view => option<string>
let getGalleryImages: galleryView => array<galleryImage>
let getGalleryImage: galleryView => option<galleryImage>
