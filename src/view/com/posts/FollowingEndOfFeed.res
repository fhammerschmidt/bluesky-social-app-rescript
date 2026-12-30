module Style = NativeStyle
type props = {}

let container = Style.Object(
  dict{
    "flexDirection": JsValue.toUnknown("row"),
    "justifyContent": JsValue.toUnknown("center"),
    "paddingTop": JsValue.toUnknown(40),
    "paddingBottom": JsValue.toUnknown(80),
    "paddingHorizontal": JsValue.toUnknown(30),
    "borderTopWidth": JsValue.toUnknown(1),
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
  <NativeView
    style={Style.Array([
      container,
      palette.border,
      Style.Object(
        dict{"minHeight": JsValue.toUnknown(NativeDimensions.get("window").height * 0.75)},
      ),
    ])}
  >
    <NativeView style=inner>
      <Text kind=#"xl-medium" style={Style.Array([FeedAvailability.textCenter, palette.text])}>
        {Lingui.trans(
          Lingui.msg({
            message: "You've reached the end of your feed! Find some more accounts to follow.",
          }),
        )}
      </Text>
      {FeedAvailability.findAccounts(translate, onPressFindAccounts)}
      {FeedAvailability.discoverFeeds(translate, palette.text, onPressDiscoverFeeds)}
    </NativeView>
  </NativeView>
}

let \"FollowingEndOfFeed" = make

// FeedPage historically accepts the actual zero-argument component function
// as its render callback. Keep that identity, without a new wrapper.
type renderCallback = unit => React.element

@module("#/view/com/posts/FollowingEndOfFeed")
external render: renderCallback = "FollowingEndOfFeed"
