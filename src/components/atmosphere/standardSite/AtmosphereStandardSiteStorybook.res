module Style = NativeStyle
module Fixtures = AtmosphereFixtures
let image = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAGklEQVR42mOQ9bsBRLpX9gMRAwoHQkGEUDgAaFoYGUn9uwMAAAAASUVORK5CYII="
let author = Fixtures.author
let authorView = Fixtures.profileView(author)

let liker = (index, handle, displayName) =>
  Fixtures.profileView({
    did: "did:plc:liker" ++
    Int.toString(index) ++
    "liker" ++
    Int.toString(index) ++
    "liker" ++
    Int.toString(index) ++
    "liker" ++
    Int.toString(index) ++ "l",
    handle,
    ?displayName,
    avatar: image,
  })

let likers = [
  liker(1, "danielle.example.com", Some("danielle yuhan")),
  liker(2, "sam.example.com", Some("Sam Okafor")),
  liker(3, "jo.example.com", None),
]

let manyLikers = Array.concat(
  likers,
  [liker(4, "mo.example.com", Some("Mo Haddad")), liker(5, "ari.example.com", None)],
)

let lotsOfLikers = Array.fromInitializer(~length=57, i =>
  Fixtures.profileView({
    did: "did:plc:lots" ++ String.padStart(Int.toString(i), 22, "0"),
    handle: "liker" ++ Int.toString(i) ++ ".example.com",
    avatar: image,
  })
)

type publicationViewer = {
  subscription?: string,
  knownSubscribers?: array<ProfileModeration.view>,
  knownSubscriberCount?: float,
}

type publication = {
  ...PublicationUtils.publication,
  uri: string,
  description: string,
  associatedRefs: array<Fixtures.refs>,
  associatedProfiles: array<ProfileModeration.view>,
  providerId?: string,
  subscriptionCount?: float,
  subscribers?: array<ProfileModeration.view>,
  viewer?: publicationViewer,
}

type article = {
  uri: string,
  title: string,
  description: string,
  image?: string,
  createdAt: string,
  readingTime?: int,
  viewer: Fixtures.galleryViewer,
  likeCount: float,
  publisher?: publication,
  associatedRefs: array<Fixtures.refs>,
  associatedProfiles: array<ProfileModeration.view>,
  providerId?: string,
}

let publicationView = (view: publication) => (view :> AtmosphereContent.publicationView)
// Typed QA fixture shape matches the SDK's article contract; no network data
// is ever admitted through this constructor.
external articleView: article => AtmosphereContent.articleView = "%identity"

let publicationRef = {
  Fixtures.uri: "at://" ++
  author.did ++
  "/" ++
  AtmosphereRecordIdentity.collectionForKind(#publication) ++ "/storybook",
  cid: "bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti",
}

let publication: publication = {
  uri: "https://example.com/field-notes",
  title: "Field Notes",
  description: "Small observations about nature, design, and everyday life.",
  logo: Nullable.make(image),
  theme: Nullable.undefined,
  associatedRefs: [publicationRef],
  associatedProfiles: [authorView],
}

let document: article = {
  uri: "https://example.com/field-notes/looking-closely",
  title: "The art of looking closely: a whole world hiding in plain sight",
  description: "A walk around the neighborhood reveals a whole world hiding in plain sight.",
  image: Fixtures.rawWelcome,
  createdAt: "2026-01-15T12:00:00.000Z",
  readingTime: 5,
  viewer: {knownLikers: likers, knownLikerCount: 5.0},
  likeCount: 27.0,
  publisher: publication,
  associatedRefs: Array.concat(
    [
      {
        Fixtures.uri: "at://" ++
        author.did ++
        "/" ++
        AtmosphereRecordIdentity.collectionForKind(#article) ++ "/storybook",
        cid: "bafyreig3yg2msah74sgvow25uxddqbabex3f3mh6hysess3w5kmgiv6zqy",
      },
    ],
    publication.associatedRefs,
  ),
  associatedProfiles: [authorView],
}

let singleKnownLikerDocument = {
  ...document,
  likeCount: 12.0,
  viewer: {knownLikers: likers->Array.slice(~start=0, ~end=1), knownLikerCount: 1.0},
}

let manyKnownLikersDocument = {
  ...document,
  likeCount: 42.0,
  viewer: {knownLikers: manyLikers, knownLikerCount: Int.toFloat(Array.length(manyLikers))},
}

let lotsOfKnownLikersDocument = {
  ...document,
  likeCount: 1234.0,
  viewer: {knownLikers: lotsOfLikers, knownLikerCount: Int.toFloat(Array.length(lotsOfLikers))},
}

let noKnownLikersDocument = {...document, viewer: {}}
let noLikersDocument = {...document, likeCount: 0.0, viewer: {}}
let noImageDocument = {...document, image: ?None}
let noPublicationDocument = {...noLikersDocument, image: ?None, publisher: ?None}

let accentTheme = (accent, accentForeground): PublicationUtils.theme => {
  accent: Nullable.make(accent),
  accentForeground: Nullable.make(accentForeground),
  background: Nullable.undefined,
  foreground: Nullable.undefined,
}

let leafletPublication = {
  ...publication,
  uri: "https://fieldnotes.leaflet.pub",
  providerId: "leaflet.pub",
  theme: Nullable.make(accentTheme("#4a7318", "#ffffff")),
}

let leafletDocument = {
  ...document,
  uri: "https://fieldnotes.leaflet.pub/looking-closely",
  providerId: "leaflet.pub",
  publisher: leafletPublication,
}

let subscribedLeafletPublication = {
  ...leafletPublication,
  description: "A weekly round up of what’s happening in the atmosphere.",
  subscriptionCount: 31.0,
  subscribers: likers,
  viewer: {knownSubscribers: likers->Array.slice(~start=0, ~end=2), knownSubscriberCount: 2.0},
}

let subscriptionUri = "at://" ++ author.did ++ "/site.standard.graph.subscription/storybook"

let subscribedDocument = {
  ...document,
  publisher: {...publication, viewer: {subscription: subscriptionUri}},
}

let themedSubscribedDocument = {
  ...leafletDocument,
  publisher: {...leafletPublication, viewer: {subscription: subscriptionUri}},
}

let notSubscribedDocument = {...document, publisher: {...publication, viewer: {}}}

module Example = {
  @react.component
  let make = (~title, ~children) =>
    <NativeView style={Style.Array([RescriptUi.gapMd])}>
      <RescriptUi.Heading2>{React.string(title)}</RescriptUi.Heading2>
      {children}
    </NativeView>
}

module ArticleExamples = {
  @react.component
  let make = () =>
    <NativeView testID="documentStorybook" style={Style.Array([RescriptUi.gapLg])}>
      <Example title="Document, image and publication bar">
        <Document view={articleView(document)} />
      </Example>
      <Example title="Document, generated header, no recommendations">
        <Document
          view={articleView({...noLikersDocument, image: ?None, publisher: leafletPublication})}
        />
      </Example>
      <Example title="Document, generated header, no description">
        <Document
          view={articleView({...leafletDocument, image: ?None, description: "", likeCount: 3.0})}
        />
      </Example>
      <Example title="Document, Leaflet publication">
        <Document view={articleView(leafletDocument)} />
      </Example>
      <Example title="Document, subscribed">
        <Document view={articleView(themedSubscribedDocument)} />
      </Example>
      <Example title="Document, no image, subscribed">
        <Document view={articleView({...themedSubscribedDocument, image: ?None})} />
      </Example>
      <Example title="Document, long publication name and subscribed pill">
        <Document
          view={articleView({
            ...subscribedDocument,
            publisher: {
              ...publication,
              viewer: {subscription: subscriptionUri},
              title: "Field Notes on Nature, Design, and Everyday Life",
            },
          })}
        />
      </Example>
      <Example title="Document, not subscribed">
        <Document view={articleView(notSubscribedDocument)} />
      </Example>
      <Example title="Document, no image">
        <Document view={articleView(noImageDocument)} />
      </Example>
      <Example title="Document, no publication or recommenders">
        <Document view={articleView(noPublicationDocument)} />
      </Example>
      <Example title="Document, one known recommender">
        <Document view={articleView(singleKnownLikerDocument)} />
      </Example>
      <Example title="Document, more known recommenders than faces (+3)">
        <Document view={articleView(manyKnownLikersDocument)} />
      </Example>
      <Example title="Document, lots of known recommenders (+55)">
        <Document view={articleView(lotsOfKnownLikersDocument)} />
      </Example>
      <Example title="Document, Activity tab related activity first">
        <Document
          view={articleView(document)}
          recommenders={{actors: likers->Array.slice(~start=1, ~end=2), actorCount: 1}}
        />
      </Example>
      <Example title="Document, Activity tab related activity only">
        <Document
          view={articleView(noKnownLikersDocument)}
          recommenders={{actors: likers, actorCount: Array.length(likers)}}
        />
      </Example>
      <Example title="Document, unreadable publication colors fall back to neutral">
        <Document
          view={articleView({
            ...noImageDocument,
            publisher: {...publication, theme: Nullable.make(accentTheme("#eeeeee", "#ffffff"))},
          })}
        />
      </Example>
      <Example title="Document compact">
        <Document variant=#compact view={articleView(document)} />
      </Example>
      <Example title="Document compact, publication colors and subscribed pill">
        <Document variant=#compact view={articleView(themedSubscribedDocument)} />
      </Example>
      <Example title="Document compact, no recommendations">
        <Document variant=#compact view={articleView({...noLikersDocument, readingTime: ?None})} />
      </Example>
    </NativeView>
}

module PublicationExamples = {
  @react.component
  let make = () =>
    <NativeView testID="publicationStorybook" style={Style.Array([RescriptUi.gapLg])}>
      <Example title="Publication, Leaflet, known subscribers">
        <PublicationCard view={publicationView(subscribedLeafletPublication)} />
      </Example>
      <Example title="Publication, themed">
        <PublicationCard
          themed=true
          view={publicationView({
            ...subscribedLeafletPublication,
            theme: Nullable.make(
              (
                {
                  background: Nullable.make("#0b0b0b"),
                  foreground: Nullable.make("#ffffff"),
                  accent: Nullable.make("#c2410c"),
                  accentForeground: Nullable.make("#ffffff"),
                }: PublicationUtils.theme
              ),
            ),
          })}
        />
      </Example>
      <Example title="Publication, subscribed">
        <PublicationCard
          view={publicationView({
            ...subscribedLeafletPublication,
            viewer: {
              knownSubscribers: likers->Array.slice(~start=0, ~end=2),
              knownSubscriberCount: 2.0,
              subscription: subscriptionUri,
            },
          })}
        />
      </Example>
      <Example title="Publication, subscribers but none known">
        <PublicationCard view={publicationView({...subscribedLeafletPublication, viewer: {}})} />
      </Example>
      <Example title="Publication, no subscribers or app">
        <PublicationCard view={publicationView({...publication, viewer: {}})} />
      </Example>
      <Example title="Publication, unknown viewer state (no Subscribe)">
        <PublicationCard view={publicationView(publication)} />
      </Example>
      <Example title="Publication compact">
        <PublicationCard variant=#compact view={publicationView(subscribedLeafletPublication)} />
        <PublicationCard
          variant=#compact view={publicationView({...subscribedLeafletPublication, viewer: {}})}
        />
      </Example>
      <Example title="Publication compact, mobile layout (Subscribe in menu)">
        <PublicationCard
          variant=#compact
          forceMobileLayout=true
          view={publicationView({...subscribedLeafletPublication, viewer: {}})}
        />
      </Example>
    </NativeView>
}

let \"DocumentStorybook" = ArticleExamples.make
let \"PublicationStorybook" = PublicationExamples.make
