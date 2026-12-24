module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {error: React.element}

let \"ErrorScreen" = React.component(({error}: props) => {
  let t = RescriptUi.useTheme()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let l = Lingui.useLingui().translate
  let onPressBack = React.useCallback1(() =>
    if navigation->Bindings.ReactNavigation.canGoBack {
      navigation->Bindings.ReactNavigation.goBack
    } else {
      navigation->Bindings.ReactNavigation.dispatch(
        ProfileHeaderShellUi.getHomeNavigationAction(
          navigation->Bindings.ReactNavigation.getState,
          #navigate,
        ),
      )
    }
  , [navigation])
  <Bindings.NativeView style={Style.Array([RescriptUi.pxXl, RescriptUi.pyMd, RescriptUi.gapMd])}>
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
    <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.mtLg])}>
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
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"ErrorScreen"
