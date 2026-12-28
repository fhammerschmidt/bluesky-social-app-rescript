module Style = NativeStyle
module Fixtures = AtmosphereFixtures

let logo = (letter, background, color) =>
  Fixtures.asUri(
    "data:image/svg+xml," ++
    Url.encodeURIComponent(
      `<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><rect width="64" height="64" fill="${background}"/><text x="32" y="43" text-anchor="middle" font-family="Arial,sans-serif" font-size="36" font-weight="700" fill="${color}">${letter}</text></svg>`,
    ),
  )

let followers = [
  Fixtures.profileView({
    did: "did:plc:follower1follower1foll",
    handle: "sam.example.com",
    avatar: Fixtures.welcome,
  }),
  Fixtures.profileView({
    did: "did:plc:follower2follower2foll",
    handle: "jo.example.com",
    avatar: Fixtures.kawaii,
  }),
  Fixtures.profileView({
    did: "did:plc:follower3follower3foll",
    handle: "lee.example.com",
    avatar: Fixtures.welcome,
  }),
]

let profile: Fixtures.profile = {
  did: "did:plc:storybookappstorybookapp",
  handle: "leaflet.pub",
  displayName: "Leaflet",
  followersCount: 6662.0,
  viewer: {knownFollowers: {count: 3.0, followers}},
}

let profileForCount = count =>
  Nullable.make(Fixtures.profileView({...profile, viewer: {knownFollowers: {count, followers}}}))

let leaflet: UseAtmosphereAppsQuery.app = {
  id: "storybook-leaflet",
  title: "Leaflet",
  description: "The easiest way to make a blog, newsletter, or website on the open social web.",
  url: "https://leaflet.pub",
  category: "writing",
  logo: logo("L", "#c65300", "#fff"),
  banner: Fixtures.welcome,
  profile: Nullable.make(Fixtures.profileView(profile)),
}

let sill = {
  ...leaflet,
  id: "storybook-sill",
  title: "Sill",
  description: "Top news shared by the people you trust. A link aggregation app for Bluesky.",
  url: "https://sill.social",
  category: "utils",
  logo: logo("S", "#ffffff", "#eb5100"),
  banner: ?None,
  profile: Nullable.make(
    Fixtures.profileView({...profile, handle: "sill.social", followersCount: 1279.0}),
  ),
}

let attie = {
  ...leaflet,
  id: "storybook-attie",
  title: "Attie",
  description: "Make your own corner of the open social web. Sites, feeds, and reports, built by describing what you want.",
  url: "https://attie.ai",
  category: "utils",
  logo: logo("a", "#6245f5", "#fff"),
  banner: ?None,
  profile: Nullable.make(
    Fixtures.profileView({...profile, handle: "attie.ai", followersCount: 4980.0}),
  ),
}

let edgeCases = [
  ("Website only", {...leaflet, profile: Nullable.undefined}),
  ("Profile only, no logo or banner", {...leaflet, url: ?None, logo: ?None, banner: ?None}),
  (
    "Follower count only",
    {...leaflet, profile: Nullable.make(Fixtures.profileView({...profile, viewer: ?None}))},
  ),
  ("No category or description", {...leaflet, category: ?None, description: ?None}),
  (
    "Long title and description",
    {
      ...leaflet,
      title: "A featured app with a remarkably long name",
      description: "A description long enough to run past the two lines the cards have room for, so it truncates instead of pushing the followers and buttons out of the card.",
    },
  ),
  ("Failed banner", {...leaflet, banner: Fixtures.asUri("data:image/png;base64,invalid")}),
]

let listingApps = [
  {
    ...leaflet,
    id: "storybook-popfeed",
    title: "Popfeed",
    url: "https://popfeed.social",
    category: "social",
    logo: logo("P", "#7053ff", "#fff"),
    description: "The home of pop culture in the Atmosphere.",
    profile: profileForCount(55.0),
  },
  {
    ...leaflet,
    id: "storybook-anisota",
    title: "Anisota",
    url: "https://anisota.net",
    category: "social",
    logo: logo("A", "#000000", "#fff"),
    description: "A peaceful social media interface that helps you be offline more and online better.",
    profile: profileForCount(100.0),
  },
  {
    ...leaflet,
    id: "storybook-plyr",
    title: "plyr.fm",
    url: "https://plyr.fm",
    category: "audio",
    logo: logo("◎", "#0a1930", "#418cff"),
    description: "Audio streaming app.",
    profile: profileForCount(57.0),
  },
  {...attie, profile: profileForCount(110.0)},
  {
    ...leaflet,
    id: "storybook-blacksky",
    title: "Blacksky",
    url: "https://blacksky.app",
    category: "feeds",
    logo: logo("✶", "#ffffff", "#111111"),
    description: "Blacksky Algorithms | virtual 3rd places run by users [ blacksky.community ]",
    profile: profileForCount(67.0),
  },
  {
    ...leaflet,
    id: "storybook-offprint",
    title: "Offprint",
    url: "https://offprint.app",
    logo: logo("ø", "#000000", "#fff"),
    description: "Publishing infrastructure for the open web. Easily build your audience, monetize your work, and share your ideas.",
    profile: profileForCount(78.0),
  },
  {
    ...leaflet,
    id: "storybook-indigo",
    title: "Indigo",
    url: "https://anilineapps.com",
    category: "social",
    logo: logo("I", "#7065ff", "#fff"),
    description: "Indigo is a beautiful third-party client for Bluesky and Mastodon that brings the two social networks together.",
    profile: Nullable.undefined,
  },
  {
    ...leaflet,
    id: "storybook-skyfeed",
    title: "SkyFeed",
    url: "https://skyfeed.eu",
    category: "feeds",
    logo: logo("S", "#12283e", "#80c9ff"),
    description: "Open feed hosting for Bluesky, serving 90,000+ community feeds.",
    profile: profileForCount(30.0),
  },
]

let metric = (app, position) => AtmosphereAppMetric.getAppMetric({app, position})

module Backdrop = {
  @react.component
  let make = (~children) => {
    let theme = RescriptUi.useTheme()
    <NativeControls.ScrollView
      horizontal=true
      style={Style.Array([RescriptUi.roundedLg, Style.Object(theme.atoms.bg_contrast_25)])}
      contentContainerStyle={Style.Array([RescriptUi.pLg, RescriptUi.gapMd, RescriptUi.alignStart])}
    >
      {children}
    </NativeControls.ScrollView>
  }
}

module Listing = {
  @react.component
  let make = () =>
    <NativeView>
      {listingApps
      ->Array.mapWithIndex((app, index) =>
        <AppListCard key=app.id app metric={metric(app, index)} />
      )
      ->React.array}
    </NativeView>
}

module Featured = {
  @react.component
  let make = () => {
    let control = BadgeUi.useDialogControl()
    let (showImages, setShowImages) = React.useState(() => true)
    let apps = [leaflet, sill]
    let label = showImages ? "Show banner placeholders" : "Load banner images"
    let width = Style.Object(dict{"width": JsValue.toUnknown(AppFeaturedCard.width)})
    <NativeView style={Style.Array([RescriptUi.gap2xl])}>
      <NativeView style={Style.Array([RescriptUi.alignStart, RescriptUi.gapMd])}>
        <RescriptUi.Text>
          {React.string("Featured cards and list rows both open the app sheet.")}
        </RescriptUi.Text>
        <BadgeUi.SmallActionButton
          label color=#secondary size=#small onPress={() => setShowImages(_ => !showImages)}
        >
          <BadgeUi.ButtonText>{React.string(label)}</BadgeUi.ButtonText>
        </BadgeUi.SmallActionButton>
      </NativeView>
      <NativeView style=RescriptUi.gapMd>
        <RescriptUi.Heading2>{React.string("Default")}</RescriptUi.Heading2>
        <Backdrop>
          {apps
          ->Array.mapWithIndex((app, index) =>
            <NativeView key=app.id style=width>
              <AppFeaturedCard
                app={{...app, banner: ?(showImages ? app.banner : None)}}
                metric={metric(app, index)}
              />
            </NativeView>
          )
          ->React.array}
        </Backdrop>
      </NativeView>
      <NativeView style=RescriptUi.gapMd>
        <RescriptUi.Heading2>{React.string("List row")}</RescriptUi.Heading2>
        {apps
        ->Array.mapWithIndex((app, index) =>
          <AppListCard key=app.id app metric={metric(app, index)} />
        )
        ->React.array}
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.alignStart, RescriptUi.gapMd])}>
        <RescriptUi.Heading2>{React.string("App sheet")}</RescriptUi.Heading2>
        <BadgeUi.SmallActionButton
          label="Open Attie app sheet"
          color=#secondary
          size=#small
          onPress={() => BadgeUi.openDialog(control)}
        >
          <BadgeUi.ButtonText>{React.string("Open Attie app sheet")}</BadgeUi.ButtonText>
        </BadgeUi.SmallActionButton>
        <AppDialog control app=attie metric={metric(attie, 0)} />
      </NativeView>
      {edgeCases
      ->Array.mapWithIndex(((title, app), index) =>
        <NativeView key=title style=RescriptUi.gapMd>
          <RescriptUi.Heading2>{React.string(title)}</RescriptUi.Heading2>
          <Backdrop>
            <NativeView style=width>
              <AppFeaturedCard app metric={metric(app, index)} />
            </NativeView>
          </Backdrop>
          <AppListCard app metric={metric(app, index)} />
        </NativeView>
      )
      ->React.array}
    </NativeView>
  }
}

let \"AppListingStorybook" = Listing.make
let \"AppFeaturedCardStorybook" = Featured.make
