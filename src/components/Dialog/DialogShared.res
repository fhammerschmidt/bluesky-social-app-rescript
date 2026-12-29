module Style = NativeStyle

module HeaderView = {
  @react.component
  let make = (~renderLeft=?, ~renderRight=?, ~children=?, ~style=?, ~onLayout=?) => {
    let theme = RescriptUi.useTheme()
    let glass = RescriptUi.isLiquidGlass
    <NativeView
      ?onLayout
      style={Style.Array([
        RescriptUi.sticky,
        RescriptUi.top0,
        RescriptUi.relative,
        RescriptUi.wFull,
        RescriptUi.pySm,
        RescriptUi.flexRow,
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
        Style.Object(dict{"minHeight": JsValue.toUnknown(glass ? 64.0 : 50.0)}),
        RescriptUi.borderB,
        Style.Object(theme.atoms.border_contrast_medium),
        Style.Object(theme.atoms.bg),
        glass
          ? Style.False
          : Style.Object(
              dict{"borderTopLeftRadius": JsValue.toUnknown(RescriptUi.roundedMdRadius)},
            ),
        glass
          ? Style.False
          : Style.Object(
              dict{"borderTopRightRadius": JsValue.toUnknown(RescriptUi.roundedMdRadius)},
            ),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {switch renderLeft {
      | Some(render) =>
        <NativeView
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(dict{"left": JsValue.toUnknown(glass ? 12.0 : 6.0)}),
          ])}
        >
          {render()}
        </NativeView>
      | None => ReactElements.undefined
      }}
      {children->Option.getOr(ReactElements.undefined)}
      {switch renderRight {
      | Some(render) =>
        <NativeView
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(dict{"right": JsValue.toUnknown(glass ? 12.0 : 6.0)}),
          ])}
        >
          {render()}
        </NativeView>
      | None => ReactElements.undefined
      }}
    </NativeView>
  }
}

let \"Header" = HeaderView.make

module HeaderTextView = {
  @react.component
  let make = (~children=?, ~style=?) =>
    <RescriptUi.Text
      maxFontSizeMultiplier=2.0
      style={Style.Array([
        RescriptUi.textLg,
        RescriptUi.textCenter,
        RescriptUi.fontSemiBold,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children->Option.getOr(ReactElements.undefined)}
    </RescriptUi.Text>
}

let \"HeaderText" = HeaderTextView.make
