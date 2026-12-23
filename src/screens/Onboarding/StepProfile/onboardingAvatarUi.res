module Catalog = OnboardingAvatarTypes
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue

type avatar = {
  image?: State.image,
  backgroundColor: Catalog.avatarColor,
  placeholder: Catalog.emoji,
  useCreatedAvatar: bool,
}

type context = {avatar: avatar, setAvatar: (avatar => avatar) => unit}
@module("#/screens/Onboarding/StepProfile/index") external useAvatar: unit => context = "useAvatar"
@get_index external getEmoji: (Catalog.emojiItems, Catalog.emojiName) => Catalog.emoji = ""
@get external borderContrastHigh: Ui.themeAtoms => Style.t = "border_contrast_high"
@get external contrast200: Ui.palette => string = "contrast_200"
@get external white: Ui.palette => string = "white"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external flexWrap: Style.t = "flex_wrap"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"

let sizeStyle = size => Style.Object(dict{"height": V.toUnknown(size), "width": V.toUnknown(size)})
let colorStyle = color => dict{"color": V.toUnknown(color)}

let icon = (component, size, color) =>
  React.jsx(
    component,
    dict{
      "height": V.toUnknown(size),
      "width": V.toUnknown(size),
      "style": V.toUnknown(colorStyle(color)),
    },
  )

module Button = {
  type props = {
    label: string,
    size: [#large | #small],
    shape: [#round],
    variant: [#solid],
    color?: [#primary | #secondary],
    onPress: unit => unknown,
    children: unknown,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = InterestTabsUi.ButtonIcon
