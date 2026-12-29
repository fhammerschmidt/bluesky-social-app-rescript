open ViewsTypes
@module("#/components/Layout") external centerWidth: float = "CENTER_COLUMN_WIDTH"
@module("#/components/Layout") external centerOffset: float = "CENTER_COLUMN_OFFSET"

type styles = {
  contentContainer: Style.t,
  container: Style.t,
  containerOffset: Style.t,
  containerScroll: Style.t,
  fixedHeight: Style.t,
}

let containerStyle = () => Style.Object(
  dict{
    "width": JsValue.toUnknown("100%"),
    "maxWidth": JsValue.toUnknown(centerWidth),
    "marginLeft": JsValue.toUnknown("auto"),
    "marginRight": JsValue.toUnknown("auto"),
  },
)

let styles: styles = NativeApi.StyleSheet.create({
  contentContainer: Style.Object(dict{"minHeight": JsValue.toUnknown("100vh")}),
  container: containerStyle(),
  containerOffset: Style.Object(
    dict{"transform": JsValue.toUnknown([{"translateX": centerOffset}])},
  ),
  containerScroll: containerStyle(),
  fixedHeight: Style.Object(dict{"height": JsValue.toUnknown("100vh")}),
})

let centeredView = (props: centeredProps, ref: ReactRef.t<NativeView.node>) => {
  let {style: ?baseStyle, ?topBorder} = props
  let rest = JsObject.omitBabelRest(props, ["style", "topBorder"])
  let palette = UsePalette.usePalette(#default)
  let {isMobile} = UseWebMediaQueries.useWebMediaQueries()
  let {centerColumnOffset} = RescriptUi.useLayoutBreakpoints()
  let {isWithinDialog} = Dialog.useDialogContext()
  let style = style(baseStyle)
  let style = if !isMobile {
    Styles.addStyle(style, styles.container)
  } else {
    style
  }
  let style = if centerColumnOffset && !isWithinDialog {
    Styles.addStyle(style, styles.containerOffset)
  } else {
    style
  }
  let style = if topBorder->Option.getOr(false) {
    style
    ->Styles.addStyle(Style.Object(dict{"borderTopWidth": JsValue.toUnknown(1.0)}))
    ->Styles.addStyle(palette.border)
  } else {
    style
  }
  React.jsx(view, ObjectSpread.copyUpdate(({ref, style}: viewDefaults), () => rest))
}

let \"CenteredView" = ReactState.forwardRefWithRefs(centeredView)

module Centered = {
  let make = \"CenteredView"
}

@get external getDataSet: dict<unknown> => Nullable.t<NativeView.dataSet> = "dataSet"
@set external setDataSet: (dict<unknown>, NativeView.dataSet) => unit = "dataSet"

let addStableGutters = rest => {
  let dataSet = switch rest->getDataSet {
  | Nullable.Value(value) => value
  | _ => Dict.make()
  }
  rest->setDataSet(dataSet)
  dataSet->Dict.set("stableGutters", NativeView.Text("1"))
}

let flatListImpl = (props: flatProps, ref: ReactRef.t<flatHandle>) => {
  let {?contentContainerStyle, style: ?baseStyle, ?contentOffset, ?desktopFixedHeight} = props
  let rest = JsObject.omitBabelRest(
    props,
    ["contentContainerStyle", "style", "contentOffset", "desktopFixedHeight"],
  )
  let {isMobile} = UseWebMediaQueries.useWebMediaQueries()
  let {centerColumnOffset} = RescriptUi.useLayoutBreakpoints()
  let {isWithinDialog} = Dialog.useDialogContext()
  let contentStyle = style(contentContainerStyle)
  let style = style(baseStyle)
  let contentStyle = if !isMobile {
    Styles.addStyle(contentStyle, styles.containerScroll)
  } else {
    contentStyle
  }
  let style = if centerColumnOffset && !isWithinDialog {
    Styles.addStyle(style, styles.containerOffset)
  } else {
    style
  }
  let (style, contentStyle) = switch contentOffset {
  | Some({y}) if y !== 0.0 => (
      Styles.addStyle(style, Style.Object(dict{"paddingTop": JsValue.toUnknown(0.0)})),
      Styles.addStyle(
        contentStyle,
        Style.Object(dict{"paddingTop": JsValue.toUnknown(Math.abs(y))}),
      ),
    )
  | _ => (style, contentStyle)
  }
  let style = switch desktopFixedHeight {
  | Some(Offset(height)) if JsValue.isTruthy(height) =>
    if !isMobile {
      addStableGutters(rest)
    }
    Styles.addStyle(
      style,
      Style.Object(
        dict{"height": JsValue.toUnknown("calc(100vh - " ++ JsValue.toString(height) ++ "px)")},
      ),
    )
  | Some(Fixed(true)) =>
    if !isMobile {
      addStableGutters(rest)
    }
    Styles.addStyle(style, styles.fixedHeight)
  | _ => style
  }
  React.jsx(
    flatRender,
    ObjectSpread.copyUpdate(
      (
        {
          ref,
          contentContainerStyle: Style.Array([styles.contentContainer, contentStyle]),
          style,
          contentOffset,
        }: flatDefaults
      ),
      () => rest,
    ),
  )
}

let \"FlatList_INTERNAL" = ReactState.forwardRefWithRefs(flatListImpl)

let scrollViewImpl = (props: scrollProps, ref: ReactRef.t<NativeView.scrollView>) => {
  let {?contentContainerStyle} = props
  let rest = JsObject.omitBabelRest(props, ["contentContainerStyle"])
  let {isMobile} = UseWebMediaQueries.useWebMediaQueries()
  let {centerColumnOffset} = RescriptUi.useLayoutBreakpoints()
  let contentStyle = style(contentContainerStyle)
  let contentStyle = if !isMobile {
    Styles.addStyle(contentStyle, styles.containerScroll)
  } else {
    contentStyle
  }
  let contentStyle = if centerColumnOffset {
    Styles.addStyle(contentStyle, styles.containerOffset)
  } else {
    contentStyle
  }
  React.jsx(
    scrollRender,
    ObjectSpread.copyUpdate(
      (
        {
          contentContainerStyle: Style.Array([styles.contentContainer, contentStyle]),
          ref,
        }: scrollDefaults
      ),
      () => rest,
    ),
  )
}

let \"ScrollView" = ReactState.forwardRefWithRefs(scrollViewImpl)

module ScrollViewComponent = {
  let make = \"ScrollView"
}
