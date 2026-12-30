module Style = NativeStyle
module Lingui = Bindings.Lingui
module Menu = LanguagePickerUi.Menu

module GradientSwatch = {
  type props = {@as("from") from_: string, @as("to") to_: string, size: float}

  let make = React.component(({from_, to_, size}: props) =>
    <ExpoLinearGradient.Swatch
      colors={[from_, to_]}
      start={{x: 0.5, y: 0.}}
      end={{x: 0.5, y: 1.}}
      style={Style.Object(
        dict{
          "width": JsValue.toUnknown(size),
          "height": JsValue.toUnknown(size),
          "borderRadius": JsValue.toUnknown(size /. 2.),
        },
      )}
    />
  )
}

type props = {value: Themes.key, onChange: Themes.key => unit}

let \"ThemePicker" = React.component(({value, onChange}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let current = Themes.\"INVITE_THEMES"->Dict.getUnsafe(value :> string)
  let labels = dict{
    "dawn": l(Lingui.msgTag`Dawn`),
    "sunlight": l(Lingui.msgTag`Sunlight`),
    "day": l(Lingui.msgTag`Day`),
    "dusk": l(Lingui.msgTag`Dusk`),
    "twilight": l(Lingui.msgTag`Twilight`),
    "night": l(Lingui.msgTag`Night`),
  }
  <Menu.Root>
    <InviteFriendsUi.MenuTrigger
      label={l(Lingui.msgTag`Pick a color theme`)}
      hint={l(Lingui.msgTag`Opens a list of color themes for the QR card`)}
    >
      {({props}) =>
        React.jsxs(
          NativePressable.raw,
          dict{
            ...props,
            "style": JsValue.toUnknown(({pressed}: NativePressable.pressedState) => Style.Object(
              dict{
                "flexDirection": JsValue.toUnknown("row"),
                "alignItems": JsValue.toUnknown("center"),
                "gap": JsValue.toUnknown(8.),
                "paddingLeft": JsValue.toUnknown(12.),
                "paddingRight": JsValue.toUnknown(14.),
                "paddingVertical": JsValue.toUnknown(7.),
                "borderRadius": JsValue.toUnknown(16.),
                "backgroundColor": JsValue.toUnknown(t.palette.contrast_50),
                "opacity": JsValue.toUnknown(pressed ? 0.7 : 1.),
              },
            )),
            "children": JsValue.toUnknown(
              React.array([
                <NativeView
                  style={Style.Object(
                    dict{
                      "flexDirection": JsValue.toUnknown("row"),
                      "alignItems": JsValue.toUnknown("center"),
                      "gap": JsValue.toUnknown(6.),
                    },
                  )}
                >
                  <GradientSwatch
                    from_=current.light.gradientFrom to_=current.light.gradientTo size={14.}
                  />
                  <RescriptUi.Text
                    style={Style.Object(
                      dict{
                        "color": JsValue.toUnknown(RescriptUi.contrast700(t.palette)),
                        "fontSize": JsValue.toUnknown(13.1),
                        "fontWeight": JsValue.toUnknown("500"),
                        "lineHeight": JsValue.toUnknown(13.1 *. 1.3),
                      },
                    )}
                  >
                    {React.string(l(Lingui.msgTag`Color`))}
                  </RescriptUi.Text>
                </NativeView>,
                React.jsx(
                  SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
                  dict{
                    "width": JsValue.toUnknown(8.),
                    "height": JsValue.toUnknown(8.),
                    "fill": JsValue.toUnknown(RescriptUi.contrast700(t.palette)),
                  },
                ),
              ]),
            ),
          },
        )}
    </InviteFriendsUi.MenuTrigger>
    <Menu.Outer>
      <Menu.Group>
        {React.array(
          Themes.\"INVITE_THEME_KEYS"->Array.map(key => {
            let theme = Themes.\"INVITE_THEMES"->Dict.getUnsafe(key :> string)
            let label = labels->Dict.getUnsafe(key :> string)
            <Menu.Item key={key :> string} label onPress={() => onChange(key)}>
              <GradientSwatch
                from_=theme.light.gradientFrom to_=theme.light.gradientTo size={18.}
              />
              <Menu.ItemText>{React.string(label)}</Menu.ItemText>
              <Menu.ItemRadio selected={key === value} />
            </Menu.Item>
          }),
        )}
      </Menu.Group>
    </Menu.Outer>
  </Menu.Root>
})

let make = \"ThemePicker"
