// Posts for the post-image Storybook: every case is drawn on both skies.
// IDs name captured files; images are local app assets. No remote player is
// started by the story.
type group = [
  | #Text
  | #Photos
  | #"Video and GIFs"
  | #Links
  | #Quotes
  | #Threads
  | #Authors
  | #Records
  | #Moderation
]

type permutation = {
  id: string,
  name: string,
  group: group,
  post: RescriptAtproto.PostView.t,
  postNumbering?: Const.numbering,
}

let groups: array<group> = [
  #Text,
  #Photos,
  #"Video and GIFs",
  #Links,
  #Quotes,
  #Threads,
  #Authors,
  #Records,
  #Moderation,
]

@module("../../../assets/kawaii.png") external landscapeAsset: ExpoAsset.asset = "default"

@module("../../../assets/images/welcome-modal-bg.jpg")
external photoAsset: ExpoAsset.asset = "default"

@module("../../../assets/images/chat-mobile-bg-light.webp")
external portraitAsset: ExpoAsset.asset = "default"

@module("../../../assets/logo.png") external avatarAsset: ExpoAsset.asset = "default"

@module("../../../assets/images/share_instagram.png")
external otherAvatarAsset: ExpoAsset.asset = "default"

let landscape = ExpoAsset.fromModule(landscapeAsset).uri
let photo = ExpoAsset.fromModule(photoAsset).uri
let portrait = ExpoAsset.fromModule(portraitAsset).uri
let avatar = ExpoAsset.fromModule(avatarAsset).uri
let otherAvatar = ExpoAsset.fromModule(otherAvatarAsset).uri

let date = "2026-11-24T18:30:00.000Z"
let cid = "bafyreie5737gdxlw5i64vzichcalba3z2v5n6icifvx5xytvske7mr3hpm"
let lastId = ref(0)

let nextId = () => {
  lastId.contents = lastId.contents + 1
  "3storybook" ++ lastId.contents->Int.toString->String.padStart(4, "0")
}

let did = name => "did:plc:" ++ name->String.replaceRegExp(/[^a-z0-9]/g, "")->String.padEnd(24, "x")
type label = {src: string, uri: string, @as("val") value: string, cts: string}

let label = (uri, value): label => {
  src: RescriptAtproto.Client.appLabelers->Array.getUnsafe(0),
  uri,
  value,
  cts: date,
}

type empty = {}

type verification = {
  verifications: array<empty>,
  verifiedStatus: [#valid],
  trustedVerifierStatus: [#none],
}

type profile = {
  @as("$type") tag: [#"app.bsky.actor.defs#profileViewBasic"],
  did: string,
  handle: string,
  displayName: string,
  avatar: string,
  associated: option<{labeler: bool}>,
  labels: array<label>,
  verification: option<verification>,
  viewer: empty,
}

type authorArgs = {
  handle?: string,
  displayName?: string,
  avatar?: string,
  verified?: bool,
  labeler?: bool,
  labels?: array<string>,
}

let author = (
  {?handle, ?displayName, avatar: ?avatarUri, ?verified, ?labeler, ?labels}: authorArgs,
): profile => {
  let handle = handle->Option.getOr("alice.example.com")
  let authorDid = did(handle)
  {
    tag: #"app.bsky.actor.defs#profileViewBasic",
    did: authorDid,
    handle,
    displayName: displayName->Option.getOr("Alice Example"),
    avatar: avatarUri->Option.getOr(avatar),
    associated: labeler->Option.getOr(false) ? Some({labeler: true}) : None,
    labels: labels->Option.getOr([])->Array.map(value => label(authorDid, value)),
    verification: verified->Option.getOr(false)
      ? Some({verifications: [], verifiedStatus: #valid, trustedVerifierStatus: #none})
      : None,
    viewer: {},
  }
}

let alice = author({})
let bob = author({handle: "bob.example.com", displayName: "Bob", avatar: otherAvatar})

type aspectRatio = {width: float, height: float}
type image = {thumb: string, fullsize: string, alt: string, aspectRatio: aspectRatio}

type galleryImage = {
  @as("$type") tag: [#"app.bsky.embed.gallery#viewImage"],
  thumbnail: string,
  fullsize: string,
  alt: string,
  aspectRatio: aspectRatio,
}

type strongRef = {uri: string, cid: string}

type externalCard = {
  uri: string,
  title: string,
  description: string,
  thumb: option<string>,
  labels: array<label>,
  associatedRefs: option<array<strongRef>>,
}

@tag("$type")
type media =
  | @as("app.bsky.embed.images#view") Images({images: array<image>})
  | @as("app.bsky.embed.gallery#view") Gallery({items: array<galleryImage>})
  | @as("app.bsky.embed.video#view")
  Video({
      cid: string,
      playlist: string,
      thumbnail: option<string>,
      aspectRatio: aspectRatio,
      presentation: option<[#gif]>,
    })
  | @as("app.bsky.embed.external#view") External({@as("external") card: externalCard})

let images = sizes => Images({
  images: sizes->Array.map(((width, height)) => {
    let src = if width < height {
      portrait
    } else if width > height {
      landscape
    } else {
      photo
    }
    {thumb: src, fullsize: src, alt: "A photo", aspectRatio: {width, height}}
  }),
})

let gallery = count => Gallery({
  items: Array.fromInitializer(~length=count, i => {
    let alternate = Int.mod(i, 2) === 1
    let src = alternate ? photo : landscape
    {
      tag: #"app.bsky.embed.gallery#viewImage",
      thumbnail: src,
      fullsize: src,
      alt: "A photo",
      aspectRatio: alternate ? {width: 1432., height: 1025.} : {width: 1920., height: 1080.},
    }
  }),
})

type videoArgs = {width?: float, height?: float, thumbnail?: bool, gif?: bool}

let video = ({?width, ?height, ?thumbnail, ?gif}: videoArgs) => {
  let width = width->Option.getOr(1920.)
  let height = height->Option.getOr(1080.)
  Video({
    cid,
    playlist: "https://video.example.com/playlist.m3u8",
    thumbnail: thumbnail->Option.getOr(true) ? Some(width < height ? portrait : landscape) : None,
    aspectRatio: {width, height},
    presentation: gif->Option.getOr(false) ? Some(#gif) : None,
  })
}

type linkArgs = {
  uri?: string,
  title?: string,
  description?: string,
  thumb?: Null.t<string>,
  labels?: array<string>,
  associatedRefs?: array<strongRef>,
}

let link = ({?uri, ?title, ?description, ?thumb, ?labels, ?associatedRefs}: linkArgs) => {
  let uri = uri->Option.getOr("https://example.com/articles/a-very-good-read")
  External({
    card: {
      uri,
      title: title->Option.getOr("A very good read about something interesting"),
      description: description->Option.getOr(
        "The first few lines of the article, as the site describes it.",
      ),
      thumb: switch thumb {
      | None => Some(landscape)
      | Some(value) => value->Null.toOption
      },
      labels: labels->Option.getOr([])->Array.map(value => label(uri, value)),
      associatedRefs,
    },
  })
}

type postRecord = {
  @as("$type") tag: [#"app.bsky.feed.post"],
  createdAt: string,
  text: string,
  facets: option<array<SdkRichText.facet>>,
}

let richText = text => {
  let rt = SdkRichText.makeText({text: text})
  SdkRichText.detectFacetsWithoutResolution(rt)
  let facets = SdkRichText.facets(rt)->Option.map(facets =>
    facets->Array.map(facet => {
      SdkRichText.copyFacetWithFeatures(
        facet,
        {
          features: facet.features->Array.map(
            feature =>
              switch SdkRichText.featureDid(feature) {
              | Some(value) => SdkRichText.copyFeatureWithDid(feature, {did: did(value)})
              | None => feature
              },
          ),
        },
      )
    })
  )
  ({tag: #"app.bsky.feed.post", createdAt: date, text: SdkRichText.text(rt), facets}: postRecord)
}

type blockedAuthor = {did: string, viewer: {blocking: string}}

@tag("$type")
type quoteTarget =
  | @as("app.bsky.embed.record#viewRecord")
  Quoted({
      uri: string,
      cid: string,
      author: profile,
      value: postRecord,
      embeds: option<array<media>>,
      labels: array<label>,
      indexedAt: string,
      likeCount: float,
      replyCount: float,
      repostCount: float,
      quoteCount: float,
      opThreadPostIndex?: float,
      opThreadPostCount?: float,
    })
  | @as("app.bsky.embed.record#viewNotFound") Deleted({uri: string, notFound: bool})
  | @as("app.bsky.embed.record#viewBlocked")
  Blocked({uri: string, blocked: bool, author: blockedAuthor})
  | @as("app.bsky.feed.defs#generatorView")
  Feed({
      uri: string,
      cid: string,
      did: string,
      creator: profile,
      displayName: string,
      description: string,
      avatar: string,
      likeCount: float,
      indexedAt: string,
    })
  | @as("app.bsky.graph.defs#listView")
  List({
      uri: string,
      cid: string,
      creator: profile,
      name: string,
      purpose: string,
      indexedAt: string,
    })

type quotedArgs = {
  text?: string,
  by?: profile,
  embeds?: array<media>,
  numbering?: Const.numbering,
  labels?: array<string>,
}

let quoted = ({?text, ?by, ?embeds, ?numbering, ?labels}: quotedArgs) => {
  let author = by->Option.getOr(bob)
  let uri = `at://${author.did}/app.bsky.feed.post/${nextId()}`
  let value = richText(text->Option.getOr("The post being quoted, with a few words of its own."))
  let labels = labels->Option.getOr([])->Array.map(value => label(uri, value))
  switch numbering {
  | None =>
    Quoted({
      uri,
      cid,
      author,
      value,
      embeds,
      labels,
      indexedAt: date,
      likeCount: 4.,
      replyCount: 1.,
      repostCount: 0.,
      quoteCount: 1.,
    })
  | Some({?opThreadPostIndex, ?opThreadPostCount}) =>
    Quoted({
      uri,
      cid,
      author,
      value,
      embeds,
      labels,
      indexedAt: date,
      likeCount: 4.,
      replyCount: 1.,
      repostCount: 0.,
      quoteCount: 1.,
      ?opThreadPostIndex,
      ?opThreadPostCount,
    })
  }
}

type recordRef = {record: quoteTarget}

@tag("$type")
type embed =
  | ...media
  | @as("app.bsky.embed.record#view") Quote({record: quoteTarget})
  | @as("app.bsky.embed.recordWithMedia#view") QuoteWithMedia({record: recordRef, media: media})

let media = (value: media) => (value :> embed)
let quote = record => Quote({record: record})
let quoteWithMedia = (record, media) => QuoteWithMedia({record: {record: record}, media})

type postArgs = {
  text?: string,
  by?: profile,
  embed?: embed,
  likes?: float,
  replies?: float,
  reposts?: float,
  labels?: array<string>,
}

type fixturePost = {
  @as("$type") tag: [#"app.bsky.feed.defs#postView"],
  uri: string,
  cid: string,
  author: profile,
  record: postRecord,
  embed: option<embed>,
  likeCount: float,
  replyCount: float,
  repostCount: float,
  quoteCount: float,
  indexedAt: string,
  labels: array<label>,
  viewer: empty,
}

external asPost: fixturePost => RescriptAtproto.PostView.t = "%identity"

let post = ({?text, ?by, ?embed, ?likes, ?replies, ?reposts, ?labels}: postArgs) => {
  let author = by->Option.getOr(alice)
  let uri = `at://${author.did}/app.bsky.feed.post/${nextId()}`
  asPost({
    tag: #"app.bsky.feed.defs#postView",
    uri,
    cid,
    author,
    record: richText(text->Option.getOr("")),
    embed,
    likeCount: likes->Option.getOr(128.),
    replyCount: replies->Option.getOr(12.),
    repostCount: reposts->Option.getOr(34.),
    quoteCount: 0.,
    indexedAt: date,
    labels: labels->Option.getOr([])->Array.map(value => label(uri, value)),
    viewer: {},
  })
}

let short = "Just setting up my sky."
let medium = "Spent the afternoon walking along the water and watching the clouds roll in. Good day for it, and the light was something else."
let long = "This is about as long as a post gets. It keeps going for a while, past where a short post would stop, so the text has to wrap over many lines and take up most of the card. Does the card still fit? Do the photos shrink, or does the text get cut off cleanly at the right line?"
let facets = "Read this from @bob.example.com: https://example.com/articles/a-very-good-read-with-a-long-address #skies #photography"

let fixture = (id, name, group, post, ~postNumbering=?): permutation =>
  switch postNumbering {
  | Some(postNumbering) => {id, name, group, post, postNumbering}
  | None => {id, name, group, post}
  }

let permutations = [
  fixture("text-short", "Short text", #Text, post({text: short})),
  fixture("text-medium", "Medium text", #Text, post({text: medium})),
  fixture("text-long", "Longest text (300 characters)", #Text, post({text: long})),
  fixture("text-facets", "Link, mention and hashtags", #Text, post({text: facets})),
  fixture(
    "text-many-lines",
    "Many short lines",
    #Text,
    post({text: "one\ntwo\nthree\nfour\nfive\nsix\nseven\neight\nnine\nten"}),
  ),
  fixture("text-emoji", "Only emoji", #Text, post({text: "🌤️☁️🦋"})),
  fixture(
    "text-rtl",
    "Right-to-left text",
    #Text,
    post({
      text: "السماء صافية اليوم، والغيوم تتحرك ببطء فوق البحر.",
    }),
  ),
  fixture(
    "text-cjk",
    "CJK text",
    #Text,
    post({
      text: "今日は空がとてもきれいでした。雲がゆっくり流れていきます。",
    }),
  ),
  fixture(
    "text-zero-counts",
    "No likes, replies or reposts",
    #Text,
    post({text: short, likes: 0., replies: 0., reposts: 0.}),
  ),
  fixture(
    "text-huge-counts",
    "Huge counts",
    #Text,
    post({text: short, likes: 1234567., replies: 45678., reposts: 987654.}),
  ),
  fixture(
    "photo-landscape",
    "One landscape photo",
    #Photos,
    post({text: short, embed: media(images([(1920., 1080.)]))}),
  ),
  fixture(
    "photo-portrait",
    "One portrait photo",
    #Photos,
    post({text: short, embed: media(images([(393., 814.)]))}),
  ),
  fixture(
    "photo-very-tall",
    "One very tall photo (1:3)",
    #Photos,
    post({text: short, embed: media(images([(400., 1200.)]))}),
  ),
  fixture(
    "photo-panorama",
    "One panorama (4:1)",
    #Photos,
    post({text: short, embed: media(images([(4000., 1000.)]))}),
  ),
  fixture(
    "photo-square",
    "One square photo",
    #Photos,
    post({text: short, embed: media(images([(1000., 1000.)]))}),
  ),
  fixture(
    "photo-no-text",
    "Photo without text",
    #Photos,
    post({embed: media(images([(1920., 1080.)]))}),
  ),
  fixture(
    "photo-two",
    "Two photos",
    #Photos,
    post({text: short, embed: media(images([(1920., 1080.), (393., 814.)]))}),
  ),
  fixture(
    "photo-three",
    "Three photos",
    #Photos,
    post({text: short, embed: media(images([(1920., 1080.), (393., 814.), (1000., 1000.)]))}),
  ),
  fixture(
    "photo-four",
    "Four photos",
    #Photos,
    post({
      text: short,
      embed: media(images([(1920., 1080.), (393., 814.), (1000., 1000.), (1920., 1080.)])),
    }),
  ),
  fixture(
    "photo-gallery",
    "Gallery of seven (first four drawn)",
    #Photos,
    post({text: short, embed: media(gallery(7))}),
  ),
  fixture(
    "photo-long-text",
    "Longest text with a tall photo",
    #Photos,
    post({text: long, embed: media(images([(393., 814.)]))}),
  ),
  fixture(
    "video-landscape",
    "Landscape video",
    #"Video and GIFs",
    post({text: short, embed: media(video({}))}),
  ),
  fixture(
    "video-portrait",
    "Portrait video (9:16)",
    #"Video and GIFs",
    post({text: short, embed: media(video({width: 1080., height: 1920.}))}),
  ),
  fixture(
    "video-square",
    "Square video",
    #"Video and GIFs",
    post({text: short, embed: media(video({width: 1080., height: 1080.}))}),
  ),
  fixture(
    "video-no-thumbnail",
    "Video without a thumbnail",
    #"Video and GIFs",
    post({text: short, embed: media(video({thumbnail: false}))}),
  ),
  fixture(
    "video-gif",
    "Uploaded GIF (video shown as a GIF)",
    #"Video and GIFs",
    post({text: short, embed: media(video({gif: true}))}),
  ),
  fixture(
    "gif-tenor",
    "Tenor GIF link",
    #"Video and GIFs",
    post({
      text: short,
      embed: media(
        link({
          uri: "https://media.tenor.com/storybookAAAAC/clouds.gif?hh=280&ww=498",
          title: "Clouds",
          description: "Alt: Clouds drifting past",
        }),
      ),
    }),
  ),
  fixture(
    "gif-tall-tenor",
    "Tall Tenor GIF link",
    #"Video and GIFs",
    post({
      text: short,
      embed: media(
        link({
          uri: "https://media.tenor.com/storybookAAAAC/tall.gif?hh=600&ww=300",
          title: "Tall",
          description: "",
          thumb: Null.Value(portrait),
        }),
      ),
    }),
  ),
  fixture(
    "link-article",
    "Link card with an image",
    #Links,
    post({text: short, embed: media(link({}))}),
  ),
  fixture(
    "link-no-image",
    "Link card without an image",
    #Links,
    post({text: short, embed: media(link({thumb: Null.null}))}),
  ),
  fixture(
    "link-long",
    "Long title and description",
    #Links,
    post({text: short, embed: media(link({title: long, description: long}))}),
  ),
  fixture(
    "link-no-title",
    "Link without a title or description",
    #Links,
    post({text: short, embed: media(link({title: "", description: "", thumb: Null.null}))}),
  ),
  fixture(
    "link-standard-site",
    "standard.site article",
    #Links,
    post({
      text: short,
      embed: media(
        link({
          uri: "https://example.com/field-notes/looking-closely",
          title: "Looking closely",
          associatedRefs: [{uri: `at://${alice.did}/site.standard.document/storybook`, cid}],
        }),
      ),
    }),
  ),
  fixture(
    "link-youtube",
    "YouTube video",
    #Links,
    post({
      text: short,
      embed: media(
        link({uri: "https://www.youtube.com/watch?v=storybook01", title: "A video about clouds"}),
      ),
    }),
  ),
  fixture(
    "link-youtube-short",
    "YouTube Short",
    #Links,
    post({
      text: short,
      embed: media(
        link({
          uri: "https://www.youtube.com/shorts/storybook01",
          title: "Clouds in a minute",
          thumb: Null.Value(portrait),
        }),
      ),
    }),
  ),
  fixture(
    "link-spotify",
    "Spotify track",
    #Links,
    post({
      text: short,
      embed: media(
        link({
          uri: "https://open.spotify.com/track/storybook01",
          title: "Head in the Clouds",
          description: "Song · Someone · 2026",
          thumb: Null.Value(photo),
        }),
      ),
    }),
  ),
  fixture(
    "link-with-quote",
    "Link card and a quote",
    #Links,
    post({text: short, embed: quoteWithMedia(quoted({}), link({}))}),
  ),
  fixture("quote-text", "Quoted post", #Quotes, post({text: short, embed: quote(quoted({}))})),
  fixture(
    "quote-long",
    "Long quoted post (four lines)",
    #Quotes,
    post({text: medium, embed: quote(quoted({text: long}))}),
  ),
  fixture(
    "quote-facets",
    "Quoted post with a link, mention and hashtags",
    #Quotes,
    post({text: short, embed: quote(quoted({text: facets}))}),
  ),
  fixture(
    "quote-with-photos",
    "Photos and a quote",
    #Quotes,
    post({
      text: short,
      embed: quoteWithMedia(quoted({}), images([(1920., 1080.), (1000., 1000.)])),
    }),
  ),
  fixture(
    "quote-with-video",
    "Video and a quote",
    #Quotes,
    post({text: short, embed: quoteWithMedia(quoted({}), video({}))}),
  ),
  fixture(
    "quote-of-photo-post",
    "Quoted post with photos (drawn as its text)",
    #Quotes,
    post({text: short, embed: quote(quoted({embeds: [images([(1920., 1080.)])]}))}),
  ),
  fixture(
    "quote-no-text",
    "Quoted post without text",
    #Quotes,
    post({text: short, embed: quote(quoted({text: "", embeds: [images([(1920., 1080.)])]}))}),
  ),
  fixture(
    "quote-deleted",
    "Quoted post was deleted",
    #Quotes,
    post({
      text: short,
      embed: quote(Deleted({uri: `at://${bob.did}/app.bsky.feed.post/deleted`, notFound: true})),
    }),
  ),
  fixture(
    "quote-blocked",
    "Quoted post is blocked",
    #Quotes,
    post({
      text: short,
      embed: quote(
        Blocked({
          uri: `at://${bob.did}/app.bsky.feed.post/blocked`,
          blocked: true,
          author: {did: bob.did, viewer: {blocking: "at://block"}},
        }),
      ),
    }),
  ),
  fixture(
    "thread-first",
    "First post of a thread",
    #Threads,
    post({text: short}),
    ~postNumbering={opThreadPostIndex: 1., opThreadPostCount: 5.},
  ),
  fixture(
    "thread-long-text-media",
    "Thread post cut off at six lines, with a photo",
    #Threads,
    post({text: long, embed: media(images([(1920., 1080.)]))}),
    ~postNumbering={opThreadPostIndex: 3., opThreadPostCount: 5.},
  ),
  fixture(
    "thread-no-text",
    "Thread post without text",
    #Threads,
    post({embed: media(images([(1920., 1080.)]))}),
    ~postNumbering={opThreadPostIndex: 12., opThreadPostCount: 12.},
  ),
  fixture(
    "thread-quoted",
    "Quoted post from a thread",
    #Threads,
    post({
      text: short,
      embed: quote(quoted({numbering: {opThreadPostIndex: 2., opThreadPostCount: 7.}})),
    }),
  ),
  fixture(
    "thread-both",
    "Thread post quoting a thread post",
    #Threads,
    post({
      text: medium,
      embed: quote(quoted({numbering: {opThreadPostIndex: 4., opThreadPostCount: 4.}})),
    }),
    ~postNumbering={opThreadPostIndex: 10., opThreadPostCount: 10.},
  ),
  fixture(
    "author-verified",
    "Verified author",
    #Authors,
    post({text: short, by: author({verified: true})}),
  ),
  fixture(
    "author-long-name",
    "Long display name and handle",
    #Authors,
    post({
      text: short,
      by: author({
        displayName: "A display name that is much too long to fit on one line of the card",
        handle: "a-very-long-handle-for-testing.bsky.social",
        verified: true,
      }),
    }),
  ),
  fixture(
    "author-no-name",
    "No display name",
    #Authors,
    post({text: short, by: author({displayName: ""})}),
  ),
  fixture(
    "author-emoji-name",
    "Emoji in the display name",
    #Authors,
    post({text: short, by: author({displayName: "☁️ Cloud Watcher 🌤️"})}),
  ),
  fixture("author-no-avatar", "No avatar", #Authors, post({text: short, by: author({avatar: ""})})),
  fixture("author-labeler", "Labeler", #Authors, post({text: short, by: author({labeler: true})})),
  fixture(
    "record-feed",
    "Feed",
    #Records,
    post({
      text: short,
      embed: quote(
        Feed({
          uri: `at://${bob.did}/app.bsky.feed.generator/clouds`,
          cid,
          did: did("feedgen"),
          creator: bob,
          displayName: "Cloud Photos",
          description: "Photos of clouds, all day.",
          avatar: photo,
          likeCount: 420.,
          indexedAt: date,
        }),
      ),
    }),
  ),
  fixture(
    "record-list",
    "List",
    #Records,
    post({
      text: short,
      embed: quote(
        List({
          uri: `at://${bob.did}/app.bsky.graph.list/clouds`,
          cid,
          creator: bob,
          name: "Cloud people",
          purpose: "app.bsky.graph.defs#curatelist",
          indexedAt: date,
        }),
      ),
    }),
  ),
  fixture(
    "moderation-post-label",
    "Post labeled adult (not shareable)",
    #Moderation,
    post({text: short, embed: media(images([(1920., 1080.)])), labels: ["porn"]}),
  ),
  fixture(
    "moderation-logged-out",
    "Author hidden from logged-out people (not shareable)",
    #Moderation,
    post({text: short, by: author({labels: ["!no-unauthenticated"]})}),
  ),
  fixture(
    "moderation-link-label",
    "Link card labeled (not shareable)",
    #Moderation,
    post({text: short, embed: media(link({labels: ["porn"]}))}),
  ),
  fixture(
    "moderation-quote-label",
    "Quoted post labeled (not shareable)",
    #Moderation,
    post({text: short, embed: quote(quoted({labels: ["porn"]}))}),
  ),
]

// Original TypeScript policy tests consume the same fixture array.
let \"PERMUTATIONS" = permutations
let \"PERMUTATION_GROUPS" = groups
