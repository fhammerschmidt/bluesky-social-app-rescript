module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {error: React.element}

let \"ErrorScreen" = React.component(({error}: props) => {
  let t = RescriptUi.useTheme()
  let navigation = ReactNavigation.useNavigation()
  let l = Lingui.useLingui().translate
  let onPressBack = () =>
    if navigation->ReactNavigation.canGoBack {
      navigation->ReactNavigation.goBack
    } else {
      navigation->ReactNavigation.dispatch(
        NavigationActions.getHomeNavigationAction(
          Some(navigation->ReactNavigation.getState),
          Some(#navigate),
        ),
      )
    }

  <NativeView style={Style.Array([RescriptUi.pxXl, RescriptUi.pyMd, RescriptUi.gapMd])}>
    <RescriptUi.Text style={Style.Array([RescriptUi.text4xl, RescriptUi.fontBold])}>
      {Lingui.trans(Lingui.msgTag`Could not load list`)}
    </RescriptUi.Text>
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        Style.Object(t.atoms.text_contrast_high),
        RescriptUi.leadingSnug,
      ])}
    >
      {error}
    </RescriptUi.Text>
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.mtLg])}>
      <ProfileListSectionUi.Button
        label={l(Lingui.msgTag`Go back`)}
        accessibilityHint={l(Lingui.msgTag`Returns to previous page`)}
        onPress=onPressBack
        size=#small
        color=#secondary
      >
        <ProfileListSectionUi.ButtonText>
          {Lingui.trans(Lingui.msgTag`Go back`)}
        </ProfileListSectionUi.ButtonText>
      </ProfileListSectionUi.Button>
    </NativeView>
  </NativeView>
})

let make = \"ErrorScreen"
