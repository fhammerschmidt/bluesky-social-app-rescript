module U = OnboardingAvatarUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module V = Bindings.JsValue

type props = {avatar: U.avatar, size?: float}

let make = React.component((props: props) => {
  let avatar = props.avatar
  let size = props.size->Option.getOr(125.)
  let t = Ui.useTheme()
  let border = U.borderContrastHigh(t.atoms)
  let imageContainer = React.useMemo3(() => {
    let dimensions = Style.Object(
      dict{
        "height": V.toUnknown(size),
        "width": V.toUnknown(size),
        "backgroundColor": V.toUnknown(avatar.backgroundColor :> string),
      },
    )
    Style.Array([
      Ui.roundedFull,
      Ui.overflowHidden,
      Ui.alignCenter,
      Ui.justifyCenter,
      Ui.border,
      border,
      dimensions,
    ])
  }, (avatar.backgroundColor, size, border))
  <View>
    <View style=imageContainer>
      {U.icon(avatar.placeholder.component, 85., U.white(t.palette))}
    </View>
  </View>
})

let \"AvatarCreatorCircle" = make
