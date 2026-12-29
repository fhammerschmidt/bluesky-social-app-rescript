@module("../../../assets/kawaii.png") external kawaiiAsset: ExpoAsset.asset = "default"

@module("../../../assets/images/welcome-modal-bg.jpg")
external welcomeAsset: ExpoAsset.asset = "default"

// The card validates photo URLs. Web assets can be served relative to origin.
let asUri = value =>
  AppEnv.isWeb && String.startsWith(value, "/") ? BrowserLocation.origin ++ value : value

let kawaii = asUri(ExpoAsset.fromModule(kawaiiAsset).uri)
let rawWelcome = ExpoAsset.fromModule(welcomeAsset).uri
let welcome = asUri(rawWelcome)

type knownFollowers = {count: float, followers: array<ProfileModeration.view>}
type profileViewer = {knownFollowers?: knownFollowers}

type profile = {
  did: string,
  handle: string,
  displayName?: string,
  avatar?: string,
  followersCount?: float,
  viewer?: profileViewer,
}

// These are deliberately synthetic, typed SDK fixture records, including IDs
// that do not denote real accounts. No production response uses this boundary.
external profileView: profile => ProfileModeration.view = "%identity"

type photo = {
  @as("$type") tag: [#"app.bsky.embed.external#viewGalleryImage"],
  thumbnail: string,
  fullsize: string,
  alt: option<string>,
  aspectRatio: {width: int, height: int},
}

let photo = (uri, width, height, alt) =>
  JsValue.toUnknown(
    (
      {
        tag: #"app.bsky.embed.external#viewGalleryImage",
        thumbnail: uri,
        fullsize: uri,
        alt,
        aspectRatio: {width, height},
      }: photo
    ),
  )

type refs = {uri: string, cid: string}

type galleryViewer = {
  knownLikers?: array<ProfileModeration.view>,
  knownLikerCount?: float,
  like?: string,
}

type gallery = {
  ...AtmosphereContent.galleryView,
  uri: string,
  providerId?: string,
  title: string,
  description: string,
  createdAt: string,
  likeCount: float,
  photoCount?: float,
  viewer: galleryViewer,
}

let galleryView = (view: gallery) => (view :> AtmosphereContent.galleryView)

let author: profile = {
  did: "did:plc:abcdefghijklmnopqrstuvwx",
  handle: "riley.example.com",
  displayName: "Riley Rivers",
}

let knownLikers = [
  profileView({
    did: "did:plc:liker1liker1liker1liker1l",
    handle: "danielle.example.com",
    displayName: "danielle yuhan",
    avatar: welcome,
  }),
  profileView({
    did: "did:plc:liker2liker2liker2liker2l",
    handle: "sam.example.com",
    displayName: "Sam Okafor",
    avatar: kawaii,
  }),
]

// No associatedRefs: the story's favorite button is read-only.
let base: gallery = {
  uri: "https://grain.social/profile/riley.example.com/gallery/storybook",
  providerId: "grain.social",
  title: "Weekend wander",
  description: "Golden hour in the field, a coffee stop in Richmond, and a first look at next year’s venue.",
  createdAt: "2026-11-21T12:00:00.000Z",
  likeCount: 7.0,
  associatedProfiles: Nullable.make([profileView(author)]),
  viewer: {knownLikers: knownLikers},
  items: [
    photo(welcome, 3, 4, Some("A long shadow across a grassy field")),
    photo(kawaii, 4, 5, None),
    photo(welcome, 16, 9, None),
    photo(kawaii, 1, 1, None),
  ],
}
