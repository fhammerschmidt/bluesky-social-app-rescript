module Style = NativeStyle

let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.component
let make = () => {
  let theme = Alf.useTheme(None)
  let {translate: l} = Lingui.useLingui()
  let navigation = ReactNavigation.useNavigation()
  let canGoBack = ReactNavigation.canGoBack(navigation)
  let onPressHome = React.useCallback2(_ => {
    if canGoBack {
      ReactNavigation.goBack(navigation)
    } else {
      navigation->ReactNavigation.dispatch(NavigationActions.getTabNavigationAction(#Home, None))
      navigation->ReactNavigation.dispatch(ReactNavigation.stackPopToTop())
    }
  }, (navigation, canGoBack))
  <Layout.ScreenView testID="notFoundView">
    <Layout.CenterView>
      <LayoutHeader.OuterView>
        <LayoutHeader.BackButtonView />
        <LayoutHeader.ContentView align=#left>
          <LayoutHeader.TitleTextView>
            {Lingui.trans(Lingui.msgTag`Page not found`)}
          </LayoutHeader.TitleTextView>
        </LayoutHeader.ContentView>
        <LayoutHeader.SlotView />
      </LayoutHeader.OuterView>
      <NativeView
        style={Style.Array([
          atom("px_xl"),
          atom("align_center"),
          atom("h_full"),
          Style.Object(dict{"paddingTop": JsValue.toUnknown(100)}),
        ])}
      >
        <Typography
          style={Style.Array([
            atom("mb_md"),
            atom("text_4xl"),
            atom("font_semi_bold"),
            Style.Object(theme.atoms.text),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Page not found`)}
        </Typography>
        <Typography
          style={Style.Array([atom("mb_md"), atom("text_md"), Style.Object(theme.atoms.text)])}
        >
          {Lingui.trans(Lingui.msgTag`We're sorry! We can't find the page you were looking for.`)}
        </Typography>
        <Button
          color=#primary
          size=#small
          label={canGoBack ? l(Lingui.msgTag`Go back`) : l(Lingui.msgTag`Go home`)}
          accessibilityLabel={canGoBack ? l(Lingui.msgTag`Go back`) : l(Lingui.msgTag`Go home`)}
          accessibilityHint={canGoBack
            ? l(Lingui.msgTag`Returns to previous page`)
            : l(Lingui.msgTag`Returns to home page`)}
          onPress=onPressHome
        >
          <Button.Text>
            {React.string(canGoBack ? l(Lingui.msgTag`Go back`) : l(Lingui.msgTag`Go home`))}
          </Button.Text>
        </Button>
      </NativeView>
    </Layout.CenterView>
  </Layout.ScreenView>
}

let \"NotFoundScreen" = make
