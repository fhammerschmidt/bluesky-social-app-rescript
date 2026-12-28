module Style = NativeStyle

@react.component
let make = (
  ~profiles: array<ProfileModeration.view>,
  ~count=0.0,
  ~size=24.0,
  ~borderColor=?,
  ~style=?,
) => {
  let theme = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  if Array.length(profiles) === 0 {
    React.null
  } else {
    let total = Math.max(count, Int.toFloat(Array.length(profiles)))
    let overflow = total > 3.0
    let shown = profiles->Array.slice(~start=0, ~end=overflow ? 2 : 3)
    let overlap = size / 3.0
    let fontSize = size * 0.4
    let ringColor = borderColor->Option.getOr(RescriptUi.backgroundColor(theme.atoms.bg))
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        style->Option.getOr(Style.Undefined),
      ])}
      accessible=false
      pointerEvents=#none
    >
      <AvatarStack
        profiles=shown size overlap borderWidth=1.0 backgroundColor=ringColor lastOnTop=true
      />
      {if overflow {
        <NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.roundedFull,
            Style.Object(RescriptUi.bgContrast200(theme.atoms)),
            Style.Object(
              dict{
                "minWidth": JsValue.toUnknown(size),
                "height": JsValue.toUnknown(size),
                "paddingLeft": JsValue.toUnknown(3.0),
                "paddingRight": JsValue.toUnknown(5.0),
                "marginLeft": JsValue.toUnknown(-overlap),
                "zIndex": JsValue.toUnknown(3.0),
                "borderWidth": JsValue.toUnknown(1.0),
                "borderColor": JsValue.toUnknown(ringColor),
              },
            ),
          ])}
        >
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontBold,
              Style.Object(theme.atoms.text_contrast_high),
              Style.Object(
                dict{
                  "fontSize": JsValue.toUnknown(fontSize),
                  "lineHeight": JsValue.toUnknown(fontSize * 1.2),
                },
              ),
            ])}
          >
            {React.string("+")}
            {React.string(Format.formatCount(i18n, total - Int.toFloat(Array.length(shown))))}
          </RescriptUi.Text>
        </NativeView>
      } else {
        ReactElements.falseNode
      }}
    </NativeView>
  }
}

let \"FacePile" = make
