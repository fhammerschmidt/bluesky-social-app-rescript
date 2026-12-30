module Syntax = RescriptAtproto.Syntax

let did = "did:plc:z72i7hdynmk6r22z27h6tvur"
let now = Date.make()
let post1Date = Syntax.toDatetimeString(DateFns.subMinutes(now, 2))
let post2Date = Syntax.toDatetimeString(DateFns.subMinutes(now, 4))
let post3Date = Syntax.toDatetimeString(DateFns.subMinutes(now, 5))

type verification = {
  verifications: array<
    {
      issuer: string,
      uri: string,
      isValid: bool,
      createdAt: string,
    },
  >,
  verifiedStatus: [#valid],
  trustedVerifierStatus: [#none],
}

type author = {
  did: string,
  handle: string,
  displayName: string,
  avatar: string,
  viewer: {muted: bool, blockedBy: bool, following: string},
  labels: array<SdkModeration.label>,
  createdAt: string,
  verification?: verification,
}

type postRecord = {
  @as("$type") tag: [#"app.bsky.feed.post"],
  createdAt: string,
  langs: array<string>,
  text: string,
}

type imageView = {
  thumb: string,
  fullsize: string,
  alt: string,
  aspectRatio: {height: float, width: float},
}

type imageEmbed = {
  @as("$type") tag: [#"app.bsky.embed.images#view"],
  images: array<imageView>,
}

type fixturePost = {
  uri: string,
  cid: string,
  author: author,
  record: postRecord,
  embed?: imageEmbed,
  replyCount: int,
  repostCount: int,
  likeCount: int,
  quoteCount: int,
  indexedAt: string,
  viewer: {threadMuted: bool, embeddingDisabled: bool},
  labels: array<SdkModeration.label>,
}

// These fixed, typed fixture objects have the wire representation of an SDK
// PostView, including its deliberately absent optional fields.
external asPostView: fixturePost => RescriptAtproto.PostView.t = "%identity"

let makeAuthor = (~index, ~authorDid, ~handle, ~displayName, ~createdAt): author => {
  did: authorDid,
  handle,
  displayName,
  avatar: `https://bsky.social/about/adi/post_${index}_avi.jpg`,
  viewer: {
    muted: false,
    blockedBy: false,
    following: `at://${did}/app.bsky.graph.follow/post${index}`,
  },
  labels: [],
  createdAt,
}

let makeRecord = (createdAt, text): postRecord => {
  tag: #"app.bsky.feed.post",
  createdAt,
  langs: ["en"],
  text,
}

let imageEmbed = (~index, ~alt, ~height, ~width): imageEmbed => {
  let image = `https://bsky.social/about/adi/post_${index}_image.jpg`
  {
    tag: #"app.bsky.embed.images#view",
    images: [{thumb: image, fullsize: image, alt, aspectRatio: {height, width}}],
  }
}

let \"DEMO_FEED": FeedApiTypes.page = {
  feed: [
    {
      post: asPostView({
        uri: "at://did:plc:pvooorihapc2lf2pijehgrdf/app.bsky.feed.post/3lniysofyll2d",
        cid: "bafyreihwh3wxxme732ylbylhhdyz7ex6t4jtu6s3gjxxvnnh4feddhg3ku",
        author: {
          ...makeAuthor(
            ~index="1",
            ~authorDid="did:plc:pvooorihapc2lf2pijehgrdf",
            ~handle="forkedriverband.bsky.social",
            ~displayName="Forked River Band",
            ~createdAt=post1Date,
          ),
          verification: {
            verifications: [
              {
                issuer: did,
                uri: `at://${did}/app.bsky.graph.verification/post1`,
                isValid: true,
                createdAt: Syntax.toDatetimeString(DateFns.subDays(now, 11)),
              },
            ],
            verifiedStatus: #valid,
            trustedVerifierStatus: #none,
          },
        },
        record: makeRecord(
          post1Date,
          "Sonoma County folks: Come tip your hats our way and see us play new and old bluegrass tunes at Sebastopol Solstice Fest on June 20th.",
        ),
        embed: imageEmbed(
          ~index="1",
          ~alt="Fake flier for Sebastapol Bluegrass Fest",
          ~height=1350.,
          ~width=900.,
        ),
        replyCount: 1,
        repostCount: 4,
        likeCount: 18,
        quoteCount: 0,
        indexedAt: post1Date,
        viewer: {threadMuted: false, embeddingDisabled: false},
        labels: [],
      }),
    },
    {
      post: asPostView({
        uri: "at://did:plc:fhhqii56ppgyh5qcm2b3mokf/app.bsky.feed.post/3lnizc7fug52c",
        cid: "bafyreienuabsr55rycirdf4ewue5tjcseg5lzqompcsh2brqzag6hvxllm",
        author: makeAuthor(
          ~index="2",
          ~authorDid="did:plc:fhhqii56ppgyh5qcm2b3mokf",
          ~handle="dinh-designs.bsky.social",
          ~displayName="Rich Dinh Designs",
          ~createdAt=post2Date,
        ),
        record: makeRecord(
          post2Date,
          "Details from our install at the Lucas residence in Joshua Tree. We populated the space with rich, earthy tones and locally-sourced materials to suit the landscape.",
        ),
        embed: imageEmbed(
          ~index="2",
          ~alt="Placeholder image of interior design",
          ~height=872.,
          ~width=598.,
        ),
        replyCount: 3,
        repostCount: 1,
        likeCount: 4,
        quoteCount: 0,
        indexedAt: post2Date,
        viewer: {threadMuted: false, embeddingDisabled: false},
        labels: [],
      }),
    },
    {
      post: asPostView({
        uri: "at://did:plc:h7fwnfejmmifveeea5eyxgkc/app.bsky.feed.post/3lnizna3g4f2t",
        cid: "bafyreiepn7obmlshliori4j34texpaukrqkyyu7cq6nmpzk4lkis7nqeae",
        author: makeAuthor(
          ~index="3",
          ~authorDid="did:plc:h7fwnfejmmifveeea5eyxgkc",
          ~handle="rodyalbuerne.bsky.social",
          ~displayName="Rody Albuerne",
          ~createdAt=post3Date,
        ),
        record: makeRecord(
          post3Date,
          "Tinkering with the basics of traditional wooden joinery in my shop lately. Starting small with this ox, made using simple mortise and tenon joints.",
        ),
        replyCount: 11,
        repostCount: 97,
        likeCount: 399,
        quoteCount: 0,
        indexedAt: post3Date,
        viewer: {threadMuted: false, embeddingDisabled: false},
        labels: [],
      }),
    },
  ],
}

let \"BOTTOM_BAR_AVI" = "https://bsky.social/about/adi/user_avi.jpg"
