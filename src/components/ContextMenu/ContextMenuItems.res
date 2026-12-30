module Style = NativeStyle
module Ui = RescriptUi

module TextView = {
  @react.componentWithProps
  let make = ({?children, ?style}: MenuTypes.itemTextProps) => {
    let theme = Ui.useTheme()
    let {disabled, destructive} = ContextMenuContext.useContextMenuItemContext()
    <Typography
      numberOfLines=2.0
      ellipsizeMode=#middle
      style={Style.Array([
        Ui.flex1,
        Ui.textMd,
        Ui.fontMedium,
        MenuTypes.styleOrUndefined(style),
        if destructive {
          Style.Object(dict{"color": JsValue.toUnknown(theme.palette->Ui.negative500)})
        } else {
          Style.False
        },
        if disabled {
          Style.Object(theme.atoms->Ui.textContrastLow)
        } else {
          Style.False
        },
      ])}
    >
      {MenuTypes.children(children)}
    </Typography>
  }
}

module IconView = {
  @react.componentWithProps
  let make = ({icon}: MenuTypes.itemIconProps) => {
    let theme = Ui.useTheme()
    let {disabled, destructive} = ContextMenuContext.useContextMenuItemContext()
    let fill = if disabled {
      theme.atoms->Ui.textContrastLow->Ui.color
    } else if destructive {
      theme.palette->Ui.negative500
    } else {
      theme.atoms.text->Ui.color
    }
    React.jsx(icon, dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(fill)})
  }
}

module RadioView = MenuTypes.RadioView

module LabelView = {
  type props = MenuTypes.labelProps

  @react.componentWithProps
  let make = ({children}: props) => {
    let theme = Ui.useTheme()
    <Typography
      style={Style.Array([
        Ui.fontSemiBold,
        Style.Object(theme.atoms.text_contrast_medium),
        Style.Object(dict{"marginBottom": JsValue.toUnknown(-8.0)}),
      ])}
    >
      {children}
    </Typography>
  }
}

module DividerView = {
  type props = Menu.DividerView.props

  @react.componentWithProps
  let make = (_: props) => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Style.Object(theme.atoms.border_contrast_low),
        Ui.flex1,
        Style.Object(dict{"borderTopWidth": JsValue.toUnknown(3.0)}),
      ])}
    />
  }
}

let \"ItemText" = TextView.make
let \"ItemIcon" = IconView.make
let \"ItemRadio" = RadioView.make
let \"LabelText" = LabelView.make
let \"Divider" = DividerView.make
