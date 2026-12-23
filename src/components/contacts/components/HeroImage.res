module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = Bindings.NativeView
module Image = Bindings.ExpoImage.AccessibleAsset

// Keep Metro's original literal asset require at the render site.
@val
external findFriendsIllustration: @as(
  "../../../../assets/images/find_friends_illustration.webp"
) _ => Bindings.ExpoImage.asset = "require"

@module("#/alf") @scope("atoms") external pl3xl: Style.t = "pl_3xl"
@module("#/alf") @scope("atoms") external pr2xl: Style.t = "pr_2xl"
@module("#/alf") @scope("atoms") external pt4xl: Style.t = "pt_4xl"
@module("#/alf") @scope("atoms") external pb3xl: Style.t = "pb_3xl"
@module("#/alf") @scope("atoms") external roundedLg: Style.t = "rounded_lg"

type props = {key?: string}

let make = React.component((_props: props) => {
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  <View
    style={Style.Array([
      Ui.wFull,
      pl3xl,
      pr2xl,
      pt4xl,
      pb3xl,
      roundedLg,
      Style.Object(dict{"backgroundColor": V.toUnknown(t.palette.primary_50)}),
    ])}
  >
    <Image
      source={findFriendsIllustration()}
      accessibilityIgnoresInvertColors=true
      style={Style.Array([Ui.wFull, Style.Object(dict{"aspectRatio": V.toUnknown(1278. /. 661.)})])}
      alt={l(
        Lingui.msgTag`An illustration depicting user avatars flowing from a contact book into the Bluesky app`,
      )}
      useAppleWebpCodec=true
    />
  </View>
})

let \"ContactsHeroImage" = make
