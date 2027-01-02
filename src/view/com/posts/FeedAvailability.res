module Style = NativeStyle
module Ui = RescriptUi

let useFindAccounts = navigation => React.useCallback1(_ => {
    if AppEnv.isWeb {
      CommonRoute.navigate(navigation, Search({params: {q: ?None}}))
    } else {
      ReactNavigation.dispatch(navigation, NavigationActions.getTabNavigationAction(#Search, None))
      ReactNavigation.popToTop(navigation)
    }
  }, [navigation])

let useDiscoverFeeds = navigation =>
  React.useCallback1(_ => CommonRoute.navigate(navigation, Feeds({params: ()})), [navigation])

let textCenter = Styles.s->Dict.getUnsafe("textCenter")
let mt20 = Styles.s->Dict.getUnsafe("mt20")
let iconContainer = Style.Object(dict{"marginBottom": JsValue.toUnknown(16)})

let iconStyle = Style.Object(
  dict{"marginLeft": JsValue.toUnknown("auto"), "marginRight": JsValue.toUnknown("auto")},
)

let searchIcon = text =>
  <NativeView style=iconContainer>
    <LegacyIcons.MagnifyingGlass
      style={Style.Array([iconStyle, text])} size={NativeSvg.Number(62.)}
    />
  </NativeView>

let findAccounts = (translate, onPress) =>
  <NativeView style={Style.Array([Ui.mtXl, Ui.alignCenter])}>
    <Button
      label={translate(Lingui.msgTag`Find accounts to follow`)}
      onPress
      color=#secondary_inverted
      size=#large
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Find accounts to follow"}))}</Button.Text>
      <Button.Icon icon={SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded"} />
    </Button>
  </NativeView>

let discoverFeeds = (translate, text, onPress) => <>
  <Text kind=#"xl-medium" style={Style.Array([textCenter, text, mt20])}>
    {Lingui.trans(Lingui.msg({message: "You can also discover new Custom Feeds to follow."}))}
  </Text>
  <NativeView style={Style.Array([Ui.mtMd, Ui.alignCenter])}>
    <Button
      label={translate(Lingui.msgTag`Discover new custom feeds`)}
      onPress
      color=#secondary_inverted
      size=#large
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Discover new custom feeds"}))}</Button.Text>
      <Button.Icon icon={SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded"} />
    </Button>
  </NativeView>
</>
