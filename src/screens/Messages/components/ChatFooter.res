module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Status = DmStatusUi
type props = {heading: string, subheading?: string, icon: TEMPLATE.icon, children?: React.element}

let \"ChatFooter" = (props: props) => {
  let t = Ui.useTheme()
  <View style={Style.Array([Status.pLg])}>
    <View
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        DmEmojiUi.justifyBetween,
        Ui.pMd,
        Ui.roundedFull,
        Style.Object(t.atoms->Status.bgContrast50),
      ])}
    >
      <View
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.flex1,
          Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(32.0)}),
        ])}
      >
        {React.jsx(
          props.icon,
          dict{
            "size": JsValue.toUnknown("md"),
            "fill": JsValue.toUnknown(t.atoms.text_contrast_medium->Ui.color),
            "style": JsValue.toUnknown(Style.Array([Status.mrSm])),
          },
        )}
        <View style={Style.Array([Ui.flex1])}>
          <Ui.Text
            numberOfLines=1.0
            style={Style.Array([
              Ui.textSm,
              Ui.fontSemiBold,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {React.string(props.heading)}
          </Ui.Text>
          {switch props.subheading {
          | Some(subheading) if subheading !== "" =>
            <Ui.Text
              numberOfLines=2.0
              style={Style.Array([
                Ui.textXs,
                Ui.leadingSnug,
                Style.Object(t.atoms.text_contrast_medium),
              ])}
            >
              {React.string(subheading)}
            </Ui.Text>
          | _ => React.null
          }}
        </View>
      </View>
      {props.children->Option.getOr(React.null)}
    </View>
  </View>
}

let \"ChatFooter" = React.component(\"ChatFooter")
