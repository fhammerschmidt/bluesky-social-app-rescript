module Style = NativeStyle
type props = {}

let container = Style.Object(
  dict{
    "height": JsValue.toUnknown("100%"),
    "flexDirection": JsValue.toUnknown("row"),
    "justifyContent": JsValue.toUnknown("center"),
    "paddingVertical": JsValue.toUnknown(40),
    "paddingHorizontal": JsValue.toUnknown(30),
  },
)

let inner = Style.Object(
  dict{"width": JsValue.toUnknown("100%"), "maxWidth": JsValue.toUnknown(460)},
)

@react.componentWithProps
let make = (_: props) => {
  let {translate} = Lingui.useLingui()
  let palette = UsePalette.usePalette(#default)
  let navigation = ReactNavigation.useNavigation()
  let onPressFindAccounts = FeedAvailability.useFindAccounts(navigation)
  let onPressDiscoverFeeds = FeedAvailability.useDiscoverFeeds(navigation)
  <NativeView style=container>
    <NativeView style=inner>
      {FeedAvailability.searchIcon(palette.text)}
      <Text kind=#"xl-medium" style={Style.Array([FeedAvailability.textCenter, palette.text])}>
        {Lingui.trans(
          Lingui.msg({
            message: "Your following feed is empty! Follow more users to see what's happening.",
          }),
        )}
      </Text>
      {FeedAvailability.findAccounts(translate, onPressFindAccounts)}
      {FeedAvailability.discoverFeeds(translate, palette.text, onPressDiscoverFeeds)}
    </NativeView>
  </NativeView>
}

let \"FollowingEmptyState" = make
