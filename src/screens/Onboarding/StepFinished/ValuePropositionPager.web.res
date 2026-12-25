module U = ValuePropositionPagerShared
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Image = Bindings.ExpoImage.AccessibleAsset
module Avatar = Bindings.ExpoImage.AccessibleString

type props = U.props

let \"ValuePropositionPager" = React.component(({step, ?avatarUri}: props) => {
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let image = U.images(t)->Array.getUnsafe(step)
  let {title, description, alt} = U.useValuePropText(step)
  <View>
    <View style={U.pictureStyle()}>
      <Image
        source=image
        style={Style.Array([Ui.wFull, Style.Object(dict{"aspectRatio": V.toUnknown(1)})])}
        alt
        accessibilityIgnoresInvertColors=false
      />
      {step == 1
        ? <Avatar
            source=avatarUri
            style={U.avatarStyle()}
            accessibilityIgnoresInvertColors=true
            alt={l(Lingui.msgTag`Your profile picture`)}
          />
        : React.null}
    </View>
    <View style={Style.Array([U.mt4xl, U.gap2xl, Ui.alignCenter])}>
      {U.dots(step)}
      <View style={Style.Array([Ui.gapSm])}>
        <Ui.Text style={U.textStyle()}>{React.string(title)}</Ui.Text>
        <Ui.Text style={U.descriptionStyle(t)}>{React.string(description)}</Ui.Text>
      </View>
    </View>
  </View>
})

let make = \"ValuePropositionPager"
