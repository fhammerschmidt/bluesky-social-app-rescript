open ViewsTypes

module OffsetProvider = {
  let make = React.Context.provider(LayoutContext.scrollbarOffsetContext)
}

let centeredViewOffsetContext: LayoutContext.offset = {isWithinOffsetView: true}
@module("#/components/Layout/layoutConstants") external centerWidth: float = "CENTER_COLUMN_WIDTH"

@val @scope("Object")
external composeViewProps: (viewDefaults, dict<unknown>) => viewDefaults = "assign"

let \"FlatList_INTERNAL" = React.memo(flatList)
let \"ScrollView" = scrollView

let borderStyle = (center, enabled, styles) =>
  if !center {
    Style.False
  } else {
    switch enabled {
    | Some(true) => Style.Array(styles())
    | Some(false) => Style.False
    | None => Style.Undefined
    }
  }

/** Deprecated: use Layout components. */
let centeredView = (props: centeredProps, ref: ReactRef.t<NativeView.node>) => {
  let {style: ?baseStyle, ?sideBorders, ?topBorder} = props
  let rest = JsObject.omitBabelRest(props, ["style", "sideBorders", "topBorder"])
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let {isWithinDialog} = DialogContext.useDialogContext()
  let {isWithinSplitView} = MessagesSplitViewContext.useIsWithinSplitView()
  let {isWithinOffsetView} = React.useContext(LayoutContext.scrollbarOffsetContext)
  let center = BreakpointsShared.shouldCenterNativeTabletContent({
    gtMobile,
    isWithinDialog,
    isWithinSplitView,
    isWithinOffsetView,
  })
  let borderColor = Style.Object(theme.atoms.border_contrast_low)
  let hairline = NativeApi.StyleSheet.value.hairlineWidth
  let style = Style.Array([
    style(baseStyle),
    center
      ? Style.Object(
          dict{
            "width": JsValue.toUnknown("100%"),
            "maxWidth": JsValue.toUnknown(centerWidth),
            "alignSelf": JsValue.toUnknown("center"),
          },
        )
      : Style.False,
    borderStyle(center, sideBorders, () => [
      Style.Object(
        dict{
          "borderLeftWidth": JsValue.toUnknown(hairline),
          "borderRightWidth": JsValue.toUnknown(hairline),
        },
      ),
      borderColor,
    ]),
    borderStyle(center, topBorder, () => [
      Style.Object(dict{"borderTopWidth": JsValue.toUnknown(hairline)}),
      borderColor,
    ]),
  ])
  <OffsetProvider value=centeredViewOffsetContext>
    {React.jsx(view, composeViewProps({ref, style}, rest))}
  </OffsetProvider>
}

let \"CenteredView" = ReactState.forwardRefWithRefs(centeredView)

module Centered = {
  let make = \"CenteredView"
}

module ScrollViewComponent = {
  let make = \"ScrollView"
}
