module Profile = ProfileModeration
module Lex = LexiconBindings

type articleView = PublicationUtils.articleView
type publicationView = PublicationUtils.publication
type galleryView = {items: array<unknown>, associatedProfiles: Nullable.t<array<Profile.view>>}
type galleryImage = Lex.externalGalleryImage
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

@module("#/lexicons") @scope(("site", "standard", "document"))
external articleType: string = "$type"

@module("#/lexicons") @scope(("site", "standard", "publication"))
external publicationType: string = "$type"

@module("#/lexicons") @scope(("social", "grain", "gallery")) external galleryType: string = "$type"

@module("#/lexicons") @scope(("place", "stream", "livestream"))
external livestreamType: string = "$type"

let \"ATMOSPHERE_CONTENT_COLLECTIONS" = {
  article: articleType,
  publication: publicationType,
  gallery: galleryType,
  livestream: livestreamType,
}

@module("#/lexicons") @scope(("app", "bsky", "actor", "defs"))
external profileSchema: Lex.schema<Profile.view> = "profileViewBasic"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external articleSchema: Lex.schema<articleView> = "viewArticle"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external publicationSchema: Lex.schema<publicationView> = "viewArticlePublication"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external gallerySchema: Lex.schema<galleryView> = "viewGallery"

let getAssociatedProfile = profiles => {
  let profile = profiles->Nullable.toOption->Option.flatMap(profiles => profiles->Array.get(0))
  Lex.asMatch(profileSchema, profile)->Nullable.toOption
}

let getProfileName = (profile, moderationOpts) => {
  let name = switch Profile.displayName(profile) {
  | Some(name) if JsValue.isTruthy(name) => name
  | _ => Handles.sanitizeHandle(Profile.handle(profile), None, None)
  }
  let moderation = switch moderationOpts {
  | Some(opts) if JsValue.isTruthy(opts) =>
    Nullable.make(Profile.moderate(profile, opts)->Profile.ui("displayName"))
  | _ => Nullable.undefined
  }
  DisplayNames.sanitizeDisplayName(name, moderation)
}

@get external bannerValue: Profile.view => unknown = "banner"

let getProfileBanner = profile => {
  let banner = bannerValue(profile)
  typeof(banner) == #string ? Some(JsValue.toString(banner)) : None
}

// Every retained entry passed both lexicon predicates above this boundary.
external narrowedGalleryImages: array<unknown> => array<galleryImage> = "%identity"

let getGalleryImages = (gallery: galleryView): array<galleryImage> =>
  gallery.items
  ->Array.filter(item =>
    Lex.isType(Lex.externalGalleryViewImage, item) &&
    Lex.matches(Lex.externalGalleryViewImage, item)
  )
  ->Array.slice(~start=0, ~end=10)
  ->narrowedGalleryImages

let getGalleryImage = gallery => getGalleryImages(gallery)->Array.get(0)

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

@get external articleDescription: articleView => string = "description"
@get @return(nullable) external articleImage: articleView => option<string> = "image"

@get @return(nullable)
external articlePublisher: articleView => option<publicationView> = "publisher"

@get
external articleProfiles: articleView => Nullable.t<array<ProfileModeration.view>> =
  "associatedProfiles"

@get
external articleRefs: articleView => Nullable.t<array<PublicationUtils.strongRef>> =
  "associatedRefs"

@get
external publicationRefs: publicationView => Nullable.t<array<PublicationUtils.strongRef>> =
  "associatedRefs"

@get
external publicationProfiles: publicationView => Nullable.t<array<ProfileModeration.view>> =
  "associatedProfiles"

@get @return(nullable)
external publicationDescription: publicationView => option<string> = "description"

@get @return(nullable)
external publicationSubscribers: publicationView => option<array<ProfileModeration.view>> =
  "subscribers"

type subscriberViewer = {
  knownSubscriberCount: Nullable.t<float>,
  knownSubscribers: Nullable.t<array<ProfileModeration.view>>,
}

@get @return(nullable)
external publicationSubscriberViewer: publicationView => option<subscriberViewer> = "viewer"

let getPublicationAuthor = view =>
  PublicationUtils.getPublicationAuthor({
    associatedRefs: publicationRefs(view),
    associatedProfiles: publicationProfiles(view),
  })

let getArticlePublicationAuthor = view =>
  PublicationUtils.getPublicationAuthor({
    associatedRefs: articleRefs(view),
    associatedProfiles: articleProfiles(view),
  })

type recommenders = {actors: array<ProfileModeration.view>, actorCount: int}

@tag("kind")
type actionSubject =
  | @as("recommend") Recommend({view: articleView})
  | @as("favorite") Favorite({view: galleryView})
  | @as("subscribe") Subscribe({view: publicationView})
