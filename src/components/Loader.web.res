module Style = NativeStyle
module Ui = RescriptUi

type props = TEMPLATE.iconProps

@react.componentWithProps
let make = (props: props) => {
  let theme = Ui.useTheme()
  let {width, height} = TEMPLATE.useIconDimensions(props)
  <NativeView
    style={Style.Array([
      Ui.relative,
      Ui.justifyCenter,
      Ui.alignCenter,
      Style.Object(dict{"width": JsValue.toUnknown(width), "height": JsValue.toUnknown(height)}),
    ])}
  >
    <div className="rotate-500ms">
      {React.jsx(
        SvgIconLoader.\"Loader_Stroke2_Corner0_Rounded",
        TEMPLATE.withIconStyle(
          props,
          Style.Array([
            Ui.absolute,
            Ui.inset0,
            Style.Object(theme.atoms.text_contrast_high),
            TEMPLATE.iconStyle(props),
          ]),
        ),
      )}
    </div>
  </NativeView>
}

let \"Loader" = make
