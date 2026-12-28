module Style = NativeStyle

module Frame = {
  @react.component
  let make = (~testID, ~icon, ~title, ~subtitle=?, ~children) =>
    <Bleed>
      <NativeView
        testID
        style={Style.Array([
          RescriptUi.pyMd,
          Style.Object(dict{"gap": JsValue.toUnknown(AtmosphereActivityConstants.headerGap)}),
        ])}
      >
        <NativeView style={Style.Array([RescriptUi.pxLg])}>
          <Eyebrow
            icon
            titleText={React.string(title)}
            subtitleText=?{subtitle->Option.map(React.string)}
            heading=true
          />
        </NativeView>
        {children}
      </NativeView>
    </Bleed>
}

module FocusButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    ref: ReactRef.callback<unknown>,
    tabIndex: option<int>,
    onFocus: unit => unit,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ViewMoreCard = {
  @react.component
  let make = (
    ~testID,
    ~label,
    ~title,
    ~preview=?,
    ~onPress,
    ~focusProps: GenericGallery.itemFocusProps,
  ) => {
    let theme = RescriptUi.useTheme()
    let cursorStyle = GenericGallery.useItemCursorStyle()
    <FocusButton
      testID
      label
      onPress
      ref=focusProps.focusRef
      tabIndex=focusProps.tabIndex
      onFocus=focusProps.onFocus
      style={Style.Array([
        RescriptUi.flexGrow,
        RescriptUi.wFull,
        RescriptUi.alignStretch,
        cursorStyle,
      ])}
    >
      {({hovered}) =>
        <NativeView
          style={Style.Array([
            RescriptUi.flexGrow,
            RescriptUi.wFull,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.gapMd,
            RescriptUi.pLg,
            RescriptUi.border,
            Style.Object(theme.atoms.bg),
            Style.Object(
              hovered ? theme.atoms.border_contrast_medium : theme.atoms.border_contrast_low,
            ),
            Style.Object(dict{"borderRadius": JsValue.toUnknown(24.0)}),
          ])}
        >
          {preview->Option.getOr(ReactElements.undefined)}
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textLg,
              RescriptUi.fontBold,
              RescriptUi.leadingSnug,
              RescriptUi.textCenter,
            ])}
          >
            {React.string(title)}
          </RescriptUi.Text>
          <NativeView
            style={Style.Array([
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              RescriptUi.roundedFull,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(44.0),
                  "height": JsValue.toUnknown(44.0),
                  "backgroundColor": JsValue.toUnknown(
                    hovered ? theme.palette.primary_600 : theme.palette.primary_500,
                  ),
                },
              ),
            ])}
          >
            {React.jsx(
              SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded",
              dict{
                "size": JsValue.toUnknown("md"),
                "fill": JsValue.toUnknown(RescriptUi.white(theme.palette)),
              },
            )}
          </NativeView>
        </NativeView>}
    </FocusButton>
  }
}
