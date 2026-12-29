module Style = NativeStyle
module Lingui = Bindings.Lingui

@module("#/alf") @scope("atoms") external leadingNormal: Style.t = "leading_normal"
@module("#/alf") @scope("atoms") external mb2xl: Style.t = "mb_2xl"

module BackButton = {
  type props = {
    size: [#small],
    color: [#secondary],
    variant: [#solid],
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@react.component
let make = (~error: string) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let navigation = ReactNavigation.useNavigation()
  let onPressBack = React.useCallback1(() => {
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
  }, [navigation])
  <NativeView style={Style.Array([RescriptUi.pxXl])}>
    {React.jsx(
      SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
      dict{
        "width": JsValue.toUnknown(48.),
        "style": JsValue.toUnknown(
          Style.Array([Style.Object(t.atoms->RescriptUi.textContrastLow)]),
        ),
      },
    )}
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textXl,
        RescriptUi.fontSemiBold,
        RescriptUi.pbMd,
        RescriptUi.ptXl,
      ])}
    >
      {Lingui.trans(Lingui.msgTag`Hmmmm, we couldn't load that moderation service.`)}
    </RescriptUi.Text>
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        leadingNormal,
        RescriptUi.pbMd,
        Style.Object(t.atoms.text_contrast_medium),
      ])}
    >
      {Lingui.trans(
        Lingui.msgTag`This moderation service is unavailable. See below for more details. If this issue persists, contact us.`,
      )}
    </RescriptUi.Text>
    <NativeView
      style={Style.Array([
        RescriptUi.relative,
        RescriptUi.pyMd,
        RescriptUi.pxLg,
        RescriptUi.roundedMd,
        mb2xl,
        Style.Object(t.atoms.bg_contrast_25),
      ])}
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.textMd, leadingNormal])}>
        {React.string(error)}
      </RescriptUi.Text>
    </NativeView>
    <NativeView style={Style.Object(dict{"flexDirection": JsValue.toUnknown("row")})}>
      <BackButton
        size=#small
        color=#secondary
        variant=#solid
        label={l(Lingui.msgTag`Go Back`)}
        accessibilityHint="Returns to previous page"
        onPress=onPressBack
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Go Back`)}</BadgeUi.ButtonText>
      </BackButton>
    </NativeView>
  </NativeView>
}

let \"ErrorState" = make
