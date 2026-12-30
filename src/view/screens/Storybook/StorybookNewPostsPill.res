module Style = NativeStyle
module Ui = RescriptUi

// Resolve local fixtures through Expo Asset on every platform.
@module("../../../../assets/kawaii.png") external avatarOne: ExpoAsset.asset = "default"

@module("../../../../assets/icons/community/germ_logo.webp")
external avatarTwo: ExpoAsset.asset = "default"

@module("../../../../assets/kawaii_smol.png") external avatarThree: ExpoAsset.asset = "default"

let avatars: array<NewPostsPill.author> = [
  {did: "storybook:one", avatar: ExpoAsset.fromModule(avatarOne).uri},
  {did: "storybook:two", avatar: ExpoAsset.fromModule(avatarTwo).uri},
  {did: "storybook:three", avatar: ExpoAsset.fromModule(avatarThree).uri},
]

type specimen = {
  name: string,
  variant?: NewPostsPill.variant,
  count?: float,
  authors?: array<NewPostsPill.author>,
  showArrow?: bool,
}

let cases = [
  {name: "Loaded, count unknown", count: 0.},
  {name: "Loaded, one post", count: 1., authors: avatars},
  {name: "Loaded, three posts", count: 3., authors: avatars},
  {name: "Four posts, one face", count: 4., authors: avatars->Array.slice(~start=0, ~end=1)},
  {name: "Many posts, two faces", count: 40., authors: avatars->Array.slice(~start=0, ~end=2)},
  {name: "Many posts, three faces", count: 40., authors: avatars},
  {name: "Many posts, no faces", count: 40.},
  {
    name: "Missing avatar",
    count: 4.,
    authors: Array.concat(
      [({did: "storybook:missing"}: NewPostsPill.author)],
      avatars->Array.slice(~start=0, ~end=1),
    ),
  },
  {
    name: "Broken avatar",
    count: 4.,
    authors: Array.concat(
      avatars->Array.slice(~start=0, ~end=1),
      [({did: "storybook:broken", avatar: "https://example.invalid/x.png"}: NewPostsPill.author)],
    ),
  },
  {name: "Fetch new posts", variant: #newPostsToFetch},
  {name: "List refresh points up", variant: #newPostsToFetch, showArrow: true},
  {name: "Notifications", variant: #new},
  {name: "Scroll to top", variant: #scrollToTop},
]

module ThemeCase = {
  @react.component
  let make = (~name) => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Ui.pMd,
        Style.Object(theme.atoms.bg),
        Style.Object(dict{"width": JsValue.toUnknown(160.), "minHeight": JsValue.toUnknown(88.)}),
      ])}
    >
      <Typography.TextView>{React.string(name)}</Typography.TextView>
      <NewPostsPill visible=true count=4. authors=avatars onPress={() => ()} />
    </NativeView>
  }
}

type header = [#home | #pager | #web]

module HeaderFixture = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let (scrollY, setScrollY) = ReactState.useFloatState(0.)
    let (header, setHeader) = ReactState.useVariantState((#home: header))
    let (expandedHeight, pinnedHeight) = switch header {
    | #home => (96., 48.)
    | #pager => (76., 44.)
    | #web => (80., 40.)
    }
    let headerHeight = Math.max(pinnedHeight, expandedHeight - scrollY)
    <NativeView style={Style.Array([Ui.gapSm])}>
      <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.flexWrap])}>
        {([#home, #pager, #web]: array<header>)
        ->Array.map(value => {
          let label = (value :> string)
          <Button
            key=label
            color={header === value ? #primary : #secondary}
            size=#small
            label={`Preview ${label} header`}
            onPress={_ => setHeader(value)}
          >
            <Button.Text>{React.string(label)}</Button.Text>
          </Button>
        })
        ->React.array}
      </NativeView>
      <NativeView
        style={Style.Array([
          Ui.roundedMd,
          Style.Object(theme.atoms.border_contrast_low),
          Ui.border,
          Style.Object(
            dict{
              "height": JsValue.toUnknown(280.),
              "maxWidth": JsValue.toUnknown(440.),
              "overflow": JsValue.toUnknown("hidden"),
            },
          ),
        ])}
      >
        <NativeControls.ScrollView
          scrollEventThrottle=16. onScroll={event => setScrollY(event.nativeEvent.contentOffset.y)}
        >
          <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(expandedHeight)})} />
          {Array.fromInitializer(~length=12, index =>
            <NativeView
              key={Int.toString(index)}
              style={Style.Array([
                Ui.pMd,
                Ui.borderB,
                Style.Object(theme.atoms.border_contrast_low),
              ])}
            >
              <Typography.TextView>
                {React.string("Example post ")}
                {React.int(index + 1)}
              </Typography.TextView>
            </NativeView>
          )->React.array}
        </NativeControls.ScrollView>
        <NativeView
          pointerEvents=#none
          style={Style.Array([
            Ui.absolute,
            Ui.z10,
            Style.Object(theme.atoms.bg),
            Ui.justifyCenter,
            Ui.pxMd,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(0.),
                "left": JsValue.toUnknown(0.),
                "right": JsValue.toUnknown(0.),
                "height": JsValue.toUnknown(headerHeight),
              },
            ),
          ])}
        >
          <Typography.TextView>{React.string((header :> string) ++ " header")}</Typography.TextView>
        </NativeView>
        <NewPostsPill
          visible=true
          count=5.
          authors=avatars
          style={Style.Array([
            Ui.absolute,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(headerHeight + 16.),
                "left": JsValue.toUnknown(0.),
                "right": JsValue.toUnknown(0.),
                "zIndex": JsValue.toUnknown(5.),
              },
            ),
          ])}
          onPress={() => ()}
        />
      </NativeView>
    </NativeView>
  }
}

// Offline fixtures: no feed, account, pager, or analytics provider required.
@react.component
let make = () => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let {fonts} = Alf.useAlf()
  let (visible, setVisible) = ReactState.useBoolState(true)
  let (presses, setPresses) = React.useState(() => 0)
  let press = () => setPresses(prev => prev + 1)
  let controlsStyle = Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm])
  <NativeView style={Style.Array([Ui.gapLg])}>
    <Typography.TextView style={Style.Array([Ui.text3xl, Ui.fontBold])}>
      {React.string("New posts pill")}
    </Typography.TextView>
    <Typography.TextView>
      {React.string(
        "Static cases use bundled images. Background and resume the app while the interactive facepile is visible to check the glass rebuild without reloading the faces. Turn on Reduce Motion in device settings to check the non-animated path.",
      )}
    </Typography.TextView>
    <NativeView style=controlsStyle>
      <Button
        color=#secondary
        size=#small
        label="Use default font size"
        onPress={_ => fonts.setFontScale(StorageKeys.Default)}
      >
        <Button.Text>{React.string("Default font")}</Button.Text>
      </Button>
      <Button
        color=#secondary
        size=#small
        label="Use large font size"
        onPress={_ => fonts.setFontScale(StorageKeys.Larger)}
      >
        <Button.Text>{React.string("Large font")}</Button.Text>
      </Button>
    </NativeView>
    <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapMd])}>
      {cases
      ->Array.map(({name, ?variant, ?count, ?authors, ?showArrow}) =>
        <NativeView
          key=name
          style={Style.Array([
            Ui.pSm,
            Ui.roundedMd,
            Style.Object(theme.atoms.bg_contrast_25),
            Style.Object(
              dict{"width": JsValue.toUnknown(220.), "minHeight": JsValue.toUnknown(88.)},
            ),
          ])}
        >
          <Typography.TextView style={Style.Array([Ui.textXs])}>
            {React.string(name)}
          </Typography.TextView>
          <NewPostsPill visible=true ?variant ?count ?authors ?showArrow onPress=press />
        </NativeView>
      )
      ->React.array}
    </NativeView>
    <Typography.TextView style={Style.Array([Ui.fontBold])}>
      {React.string("Themes")}
    </Typography.TextView>
    <NativeView style=controlsStyle>
      {([#light, #dim, #dark]: array<AlfSdk.themeName>)
      ->Array.map(theme => {
        let name = (theme :> string)
        <Ui.ThemeProvider key=name theme>
          <ThemeCase name />
        </Ui.ThemeProvider>
      })
      ->React.array}
    </NativeView>
    <Typography.TextView style={Style.Array([Ui.fontBold])}>
      {React.string("Long translated wording")}
    </Typography.TextView>
    <NativeView
      style={Style.Array([
        Ui.pSm,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(
          dict{"maxWidth": JsValue.toUnknown(260.), "minHeight": JsValue.toUnknown(90.)},
        ),
      ])}
    >
      <NewPostsPill
        visible=true
        variant=#newPostsToFetch
        text={translate(Lingui.msgTag`New posts are ready to load from the people you follow`)}
        label={translate(Lingui.msgTag`Load new posts from the people you follow`)}
        onPress=press
      />
    </NativeView>
    <Typography.TextView style={Style.Array([Ui.fontBold])}>
      {React.string("Show, hide, re-show, press during exit")}
    </Typography.TextView>
    <NativeView style=controlsStyle>
      <Button color=#secondary size=#small label="Show pill" onPress={_ => setVisible(true)}>
        <Button.Text>{React.string("Show")}</Button.Text>
      </Button>
      <Button color=#secondary size=#small label="Hide pill" onPress={_ => setVisible(false)}>
        <Button.Text>{React.string("Hide")}</Button.Text>
      </Button>
      <Typography.TextView>
        {React.string("Presses: ")}
        {React.int(presses)}
      </Typography.TextView>
    </NativeView>
    <NativeView
      style={Style.Array([Ui.justifyCenter, Style.Object(dict{"height": JsValue.toUnknown(80.)})])}
    >
      <NewPostsPill visible count=8. authors=avatars onPress=press />
    </NativeView>
    <Typography.TextView style={Style.Array([Ui.fontBold])}>
      {React.string("Scrollable header placement")}
    </Typography.TextView>
    <HeaderFixture />
  </NativeView>
}

let \"NewPostsPill" = make
