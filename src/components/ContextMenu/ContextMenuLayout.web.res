module Style = NativeStyle
module Ui = RescriptUi

module Auxiliary = {
  @react.componentWithProps
  let make = (_: ContextMenuTypes.auxiliaryProps) => React.null
}

module OuterView = {
  @react.componentWithProps
  let make = ({children, ?label, ?style, ?onCloseAutoFocus}: ContextMenuTypes.outerProps) => {
    let theme = Ui.useTheme()
    <Menu.OuterView ?style ?onCloseAutoFocus>
      {switch label {
      | Some(label) if label !== "" =>
        <Typography
          numberOfLines=1.0
          style={Style.Array([
            Ui.plSm,
            Ui.ptMd,
            Ui.prLg,
            Ui.pbMd,
            Ui.textXs,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {React.string(label)}
        </Typography>
      | _ => React.null
      }}
      {children}
    </Menu.OuterView>
  }
}

let \"AuxiliaryView" = Auxiliary.make
let \"Outer" = OuterView.make
