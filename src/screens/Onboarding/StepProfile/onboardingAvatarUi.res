module Catalog = OnboardingAvatarTypes
module Ui = RescriptUi
module Style = Bindings.NativeStyle

type avatar = {
  image: option<State.image>,
  placeholder: Catalog.emoji,
  backgroundColor: Catalog.avatarColor,
  useCreatedAvatar: bool,
}

type context = {avatar: avatar, setAvatar: (avatar => avatar) => unit}
// Preserve upstream's empty default object without pretending it contains an avatar.
type emptyContext = {}

@module("react")
external createEmptyContext: emptyContext => React.Context.t<context> = "createContext"

let avatarContext = createEmptyContext({})
Bindings.ReactState.setContextDisplayName(avatarContext, "AvatarContext")
let \"AvatarContext" = avatarContext
let useAvatar = () => React.useContext(avatarContext)
@get_index external getEmoji: (Catalog.emojiItems, Catalog.emojiName) => Catalog.emoji = ""
@get external borderContrastHigh: Ui.themeAtoms => Style.t = "border_contrast_high"
@get external contrast200: Ui.palette => string = "contrast_200"
@get external white: Ui.palette => string = "white"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external flexWrap: Style.t = "flex_wrap"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"

let sizeStyle = size => Style.Object(
  dict{"height": Bindings.JsValue.toUnknown(size), "width": Bindings.JsValue.toUnknown(size)},
)

let colorStyle = color => dict{"color": Bindings.JsValue.toUnknown(color)}

let icon = (component, size, color) =>
  React.jsx(
    component,
    dict{
      "height": Bindings.JsValue.toUnknown(size),
      "width": Bindings.JsValue.toUnknown(size),
      "style": Bindings.JsValue.toUnknown(colorStyle(color)),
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

// Eager initial record and the original functional React state setter.
@module("react")
external useAvatarState: avatar => (avatar, (avatar => avatar) => unit) = "useState"

// Preserve the original enumerable own properties (including symbols) rather
// than rebuilding a closed ReScript record when updating avatar state.
module Updates: {
  let clearPhoto: avatar => avatar
  let setPhoto: (avatar, State.image) => avatar
  let selectEmoji: (avatar, Catalog.emoji) => avatar
  let selectColor: (avatar, Catalog.avatarColor) => avatar
} = {
  external fields: avatar => dict<unknown> = "%identity"
  external asAvatar: dict<unknown> => avatar = "%identity"

  let clearPhoto = prev =>
    asAvatar(
      dict{
        ...fields(prev),
        "image": Bindings.JsValue.toUnknown(None),
        "useCreatedAvatar": Bindings.JsValue.toUnknown(true),
      },
    )

  let setPhoto = (prev, image) =>
    asAvatar(
      dict{
        ...fields(prev),
        "image": Bindings.JsValue.toUnknown(image),
        "useCreatedAvatar": Bindings.JsValue.toUnknown(false),
      },
    )

  let selectEmoji = (prev, emoji) =>
    asAvatar(dict{...fields(prev), "placeholder": Bindings.JsValue.toUnknown(emoji)})

  let selectColor = (prev, color) =>
    asAvatar(dict{...fields(prev), "backgroundColor": Bindings.JsValue.toUnknown(color)})
}
