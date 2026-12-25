module U = OnboardingAvatarUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module Image = Bindings.ExpoImage.TransitionImage
module Button = U.Button
module ButtonIcon = U.ButtonIcon

type props = {openLibrary: unit => unknown, openCreator: unit => unknown}

let \"AvatarCircle" = React.component((props: props) => {
  let {openLibrary, openCreator} = props
  let {translate: l} = Lingui.useLingui()
  let t = Ui.useTheme()
  let {avatar} = U.useAvatar()
  let images = React.useMemo2(
    () => Style.Array([
      Ui.roundedFull,
      Ui.overflowHidden,
      Ui.alignCenter,
      Ui.justifyCenter,
      Ui.border,
      Style.Object(t.atoms.border_contrast_low),
      Style.Object(t.atoms.bg_contrast_25),
      U.sizeStyle(200.),
    ]),
    (t.atoms.bg_contrast_25, t.atoms.border_contrast_low),
  )
  <View>
    {if avatar.useCreatedAvatar {
      <AvatarCreatorCircle avatar size=200. />
    } else {
      switch avatar.image {
      | Some(image) if V.isTruthy(image) =>
        <Image
          source=image.path
          style=images
          accessibilityIgnoresInvertColors=true
          transition={{duration: 300., effect: #"cross-dissolve"}}
        />
      | _ =>
        <View style=images>
          {U.icon(
            SvgIconStreamingLive.\"StreamingLive_Stroke2_Corner0_Rounded",
            100.,
            U.contrast200(t.palette),
          )}
        </View>
      }
    }}
    <View
      style={Style.Array([
        Ui.absolute,
        Style.Object(dict{"bottom": V.toUnknown(2), "right": V.toUnknown(2)}),
      ])}
    >
      <Button
        label={l(Lingui.msgTag`Select an avatar`)}
        size=#large
        shape=#round
        variant=#solid
        color=#primary
        onPress={avatar.useCreatedAvatar ? openCreator : openLibrary}
      >
        {V.toUnknown(<ButtonIcon icon=SvgIconPencil.\"Pencil_Stroke2_Corner0_Rounded" />)}
      </Button>
    </View>
  </View>
})

let make = \"AvatarCircle"
