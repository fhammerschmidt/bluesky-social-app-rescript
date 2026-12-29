// These are projections of open generated Lexicon views, not reconstructed
// records. The schema checks at the response boundary retain SDK identities.
module Content = AtmosphereContent
type popularity = {knownCount: float, totalCount: float}
type viewer = {knownLikerCount: Nullable.t<float>, knownSubscriberCount: Nullable.t<float>}
@get external articleUri: Content.articleView => string = "uri"
@get external publicationUri: Content.publicationView => string = "uri"
@get external galleryUri: Content.galleryView => string = "uri"
@get external livestreamUri: Content.livestreamView => string = "uri"
@get @return(nullable) external articleImage: Content.articleView => option<string> = "image"

@get @return(nullable)
external articlePublisher: Content.articleView => option<Content.publicationView> = "publisher"

@get @return(nullable) external publicationLogo: Content.publicationView => option<string> = "logo"

@get @return(nullable)
external galleryThumbnail: Content.galleryImage => option<string> = "thumbnail"

@get
external publicationAuthorRefs: Content.publicationView => Nullable.t<
  array<PublicationUtils.strongRef>,
> = "associatedRefs"

@get
external publicationAuthorProfiles: Content.publicationView => Nullable.t<
  array<ProfileModeration.view>,
> = "associatedProfiles"

@get external articleViewer: Content.articleView => Nullable.t<viewer> = "viewer"
@get external galleryViewer: Content.galleryView => Nullable.t<viewer> = "viewer"
@get external publicationViewer: Content.publicationView => Nullable.t<viewer> = "viewer"
@get @return(nullable) external articleLikeCount: Content.articleView => option<float> = "likeCount"
@get @return(nullable) external galleryLikeCount: Content.galleryView => option<float> = "likeCount"

@get @return(nullable)
external subscriptionCount: Content.publicationView => option<float> = "subscriptionCount"

let publicationAuthor = view =>
  PublicationUtils.getPublicationAuthor({
    associatedRefs: publicationAuthorRefs(view),
    associatedProfiles: publicationAuthorProfiles(view),
  })

let getKnownLikers = viewer =>
  viewer
  ->Nullable.toOption
  ->Option.flatMap(v => v.knownLikerCount->Nullable.toOption)
  ->Option.getOr(0.0)

let getKnownSubscribers = viewer =>
  viewer
  ->Nullable.toOption
  ->Option.flatMap(v => v.knownSubscriberCount->Nullable.toOption)
  ->Option.getOr(0.0)

let getPopularity = content =>
  switch content {
  | Content.Article({view}) => {
      knownCount: getKnownLikers(articleViewer(view)),
      totalCount: articleLikeCount(view)->Option.getOr(0.0),
    }
  | Gallery({view}) => {
      knownCount: getKnownLikers(galleryViewer(view)),
      totalCount: galleryLikeCount(view)->Option.getOr(0.0),
    }
  | Publication({view}) => {
      knownCount: getKnownSubscribers(publicationViewer(view)),
      totalCount: subscriptionCount(view)->Option.getOr(0.0),
    }
  | Livestream(_) => {knownCount: 0.0, totalCount: 0.0}
  }

let hasImage = (content, opts) =>
  switch content {
  | Content.Article({view}) => JsValue.isTruthy(articleImage(view))
  | Gallery(_) => true
  | Publication({view}) =>
    switch publicationAuthor(view) {
    | Some(author) =>
      JsValue.isTruthy(Content.getProfileBanner(author)) &&
      !(
        ProfileModeration.moderate(author, opts)
        ->ProfileModeration.ui("banner")
        ->ProfileModeration.blur
      )

    | None => false
    }
  | Livestream(_) => false
  }

@get external livestreamTitle: AtmosphereContent.livestreamView => string = "title"
@get external livestreamImage: AtmosphereContent.livestreamView => option<string> = "image"
