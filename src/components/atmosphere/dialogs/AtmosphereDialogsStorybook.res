module Style = NativeStyle
module Fixtures = AtmosphereFixtures
module Story = AtmosphereStandardSiteStorybook
let likeUri = "at://did:plc:storybook/storybook/storybook"

let recommend = providerId => AtmosphereWelcomeState.Recommend({
  view: Story.articleView({
    ...Story.document,
    likeCount: 1.0,
    viewer: {like: likeUri},
    image: ?None,
    ?providerId,
  }),
})

let subscribe = providerId => AtmosphereWelcomeState.Subscribe({
  view: Story.publicationView({
    ...Story.publication,
    subscriptionCount: 32.0,
    viewer: {subscription: likeUri},
    ?providerId,
  }),
})

let subjects = [
  ("Article, known app", recommend(Some("leaflet.pub"))),
  ("Article, own website", recommend(None)),
  (
    "Gallery",
    AtmosphereWelcomeState.Favorite({
      view: Fixtures.galleryView({...Fixtures.base, likeCount: 8.0, viewer: {like: likeUri}}),
    }),
  ),
  ("Publication, known app", subscribe(Some("leaflet.pub"))),
  ("Publication, own website", subscribe(None)),
]

module WelcomeButton = {
  @react.component
  let make = (~title, ~subject) => {
    let {
      atmosphereFirstActionWelcomeDialogControl: control,
    } = AtmosphereWelcomeState.useGlobalDialogsControlContext()
    <BadgeUi.SmallActionButton
      label=title color=#secondary size=#small onPress={() => control.open_(subject)}
    >
      <BadgeUi.ButtonText>{React.string(title)}</BadgeUi.ButtonText>
    </BadgeUi.SmallActionButton>
  }
}

@react.component
let make = () => {
  let aboutControl = BadgeUi.useDialogControl()
  <NativeView style={Style.Array([RescriptUi.gapLg])}>
    <NativeView style={Style.Array([RescriptUi.gapMd])}>
      <RescriptUi.Heading2>{React.string("About the Atmosphere")}</RescriptUi.Heading2>
      <NativeView style={Style.Array([RescriptUi.flexRow])}>
        <BadgeUi.SmallActionButton
          label="Open" color=#secondary size=#small onPress={() => BadgeUi.openDialog(aboutControl)}
        >
          <BadgeUi.ButtonText>{React.string("Open")}</BadgeUi.ButtonText>
        </BadgeUi.SmallActionButton>
      </NativeView>
      <AboutAtmosphereDialog control=aboutControl />
    </NativeView>
    <NativeView style={Style.Array([RescriptUi.gapMd])}>
      <RescriptUi.Heading2>{React.string("First-action welcome")}</RescriptUi.Heading2>
      <RescriptUi.Text>
        {React.string("The card previews are inert, so nothing in them can write a record.")}
      </RescriptUi.Text>
      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.flexWrap, RescriptUi.gapSm])}>
        {subjects
        ->Array.map(((title, subject)) => <WelcomeButton key=title title subject />)
        ->React.array}
      </NativeView>
    </NativeView>
  </NativeView>
}

let \"AtmosphereDialogsStorybook" = make
