module U = OnboardingAvatarUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module Catalog = OnboardingAvatarTypes
module Button = U.Button
module ButtonIcon = U.ButtonIcon
module Text = Ui.Text
module Child = Bindings.ReactElements

let activeBorderWidth = 3

let activeBorderStyles = Style.Object(
  dict{
    "top": V.toUnknown(-activeBorderWidth),
    "bottom": V.toUnknown(-activeBorderWidth),
    "left": V.toUnknown(-activeBorderWidth),
    "right": V.toUnknown(-activeBorderWidth),
    "opacity": V.toUnknown(0.5),
    "borderWidth": V.toUnknown(3),
  },
)

let activeBorder = color =>
  <View
    style={Style.Array([
      Ui.absolute,
      Ui.roundedFull,
      activeBorderStyles,
      Style.Object(dict{"borderColor": V.toUnknown(color)}),
    ])}
  />

type props = {
  @as("type") kind: [#emojis | #colors],
  avatar: U.avatar,
  setAvatar: (U.avatar => U.avatar) => unit,
}

let \"AvatarCreatorItems" = React.component((props: props) => {
  let {kind, avatar, setAvatar} = props
  let {translate: l} = Lingui.useLingui()
  let t = Ui.useTheme()
  let isEmojis = kind === #emojis
  let onSelectEmoji = React.useCallback1(
    emoji => setAvatar(prev => {...prev, placeholder: U.getEmoji(Catalog.emojiItems, emoji)}),
    [setAvatar],
  )
  let onSelectColor = React.useCallback1(
    color => setAvatar(prev => {...prev, backgroundColor: color}),
    [setAvatar],
  )
  <View style={Style.Array([Ui.wFull])}>
    <Text style={Style.Array([Ui.pbMd, Style.Object(t.atoms.text_contrast_medium)])}>
      {isEmojis
        ? Lingui.trans(Lingui.msg({message: "Select an emoji"}))
        : Lingui.trans(Lingui.msg({message: "Select a color"}))}
    </Text>
    <View style={Style.Array([Ui.flexRow, U.alignStart, Ui.justifyStart, U.flexWrap, Ui.gapMd])}>
      {React.array(
        isEmojis
          ? Catalog.emojiNames->Array.map(emojiName => {
              let emoji = U.getEmoji(Catalog.emojiItems, emojiName)
              React.jsxsKeyed(
                Button.make,
                {
                  label: l(
                    Lingui.msgTag`Select the ${Lingui.Text(
                      emojiName :> string,
                    )} emoji as your avatar`,
                  ),
                  size: #small,
                  shape: #round,
                  variant: #solid,
                  color: #secondary,
                  onPress: () => {
                    onSelectEmoji(emojiName)
                    V.toUnknown()
                  },
                  children: V.toUnknown([
                    Child.Element(<ButtonIcon icon=emoji.component />),
                    avatar.placeholder.name === emojiName
                      ? Child.Element(activeBorder(avatar.backgroundColor :> string))
                      : Child.False,
                  ]),
                },
                ~key=emojiName :> string,
                (),
              )
            })
          : Catalog.avatarColors->Array.map(color =>
              <Button
                key={color :> string}
                label={l(Lingui.msgTag`Choose this color as your avatar`)}
                size=#small
                shape=#round
                variant=#solid
                onPress={() => {
                  onSelectColor(color)
                  V.toUnknown()
                }}
              >
                {V.toUnknown(
                  (ctx: Ui.interaction) =>
                    Child.fragmentChildren([
                      Child.Element(
                        <View
                          style={Style.Array([
                            Ui.absolute,
                            U.inset0,
                            Ui.roundedFull,
                            Style.Object(
                              dict{
                                "opacity": V.toUnknown(ctx.hovered || ctx.pressed ? 0.8 : 1.),
                                "backgroundColor": V.toUnknown(color :> string),
                              },
                            ),
                          ])}
                        />,
                      ),
                      avatar.backgroundColor === color
                        ? Child.Element(activeBorder(color :> string))
                        : Child.False,
                    ]),
                )}
              </Button>
            ),
      )}
    </View>
  </View>
})

let make = \"AvatarCreatorItems"
