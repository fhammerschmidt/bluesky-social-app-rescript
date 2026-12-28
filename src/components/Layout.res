module Style = NativeStyle
module Ui = RescriptUi

module OffsetProvider = {
  let make = React.Context.provider(LayoutContext.scrollbarOffsetContext)
}

@module("#/alf") @scope(("atoms", "scrollbar_offset"))
external scrollbarTransform: array<LayoutGeometry.transform> = "transform"

let conditional = (enabled, style) => enabled ? style : Style.False
let baseStyle = style => style->Option.getOr(Style.Undefined)

type styled = {style: Style.t}
type styledChildren = {style: Style.t, children: React.element}
@module("react-native") external styledView: React.component<styled> = "View"
@module("react-native") external viewWithChildren: React.component<styledChildren> = "View"
@val @scope("Object") external viewProps: (styled, dict<unknown>) => styled = "assign"

@val @scope("Object")
external centerProps: (styled, dict<unknown>, {children: React.element}) => styledChildren =
  "assign"

module WebCenterBorders = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {gtMobile} = Ui.useBreakpoints()
    let {centerColumnOffset} = Ui.useLayoutBreakpoints()
    gtMobile
      ? <NativeView
          style={Style.Array([
            Ui.fixed,
            Ui.inset0,
            Ui.borderL,
            Ui.borderR,
            Style.Object(theme.atoms.border_contrast_low),
            Ui.web(
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(602.),
                  "left": JsValue.toUnknown("50%"),
                  "transform": JsValue.toUnknown(
                    Array.concat(
                      [
                        {LayoutGeometry.translateX: Css("-50%")},
                        {
                          translateX: Pixels(
                            centerColumnOffset ? LayoutConstants.centerColumnOffset : 0.,
                          ),
                        },
                      ],
                      scrollbarTransform,
                    ),
                  ),
                },
              ),
            ),
          ])}
        />
      : React.null
  }

  let make = React.memo(make)
}

module NativeCenterBorders = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    <NativeView
      pointerEvents=#none
      style={Style.Array([
        Ui.absolute,
        Ui.top0,
        Ui.bottom0,
        Ui.borderL,
        Ui.borderR,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(
          dict{
            "alignSelf": JsValue.toUnknown("center"),
            "width": JsValue.toUnknown(LayoutConstants.centerColumnWidth + 2.),
            "zIndex": JsValue.toUnknown(1),
          },
        ),
      ])}
    />
  }

  let make = React.memo(make)
}

module ScreenView = {
  type props = {
    ...NativeView.props,
    noInsetTop?: bool,
    minimalShell?: bool,
    fullBleed?: bool,
  }

  @react.componentWithProps
  let make = (props: props) => {
    let {?style, ?noInsetTop, ?minimalShell, ?fullBleed} = props
    let rest = JsObject.omitBabelRest(props, ["style", "noInsetTop", "minimalShell", "fullBleed"])
    let {top} = NativeSafeArea.useInsets()
    let {isWithinSplitView} = MessagesSplitViewContext.useIsWithinSplitView()
    let {gtMobile} = Ui.useBreakpoints()
    MinimalMode.useEnableMinimalShellModeForScreen(
      Some({enabled: minimalShell->Option.getOr(false)}),
    )
    let fullBleed = fullBleed->Option.getOr(false)
    <>
      {if !fullBleed && !isWithinSplitView {
        if AppEnv.isWeb {
          <WebCenterBorders />
        } else if gtMobile {
          <NativeCenterBorders />
        } else {
          React.null
        }
      } else {
        React.null
      }}
      {React.jsx(
        styledView,
        viewProps(
          {
            style: Style.Array([
              Ui.utilScreenOuter,
              Style.Object(
                dict{"paddingTop": JsValue.toUnknown(noInsetTop->Option.getOr(false) ? 0. : top)},
              ),
              conditional(
                isWithinSplitView,
                Style.Object(dict{"maxHeight": JsValue.toUnknown("100%")}),
              ),
              baseStyle(style),
            ]),
          },
          rest,
        ),
      )}
    </>
  }

  let make = React.memo(make)
}

module CenterView = {
  type props = {...NativeView.props, ignoreTabletLayoutOffset?: bool}

  @react.componentWithProps
  let make = (props: props) => {
    let {?children, ?style, ?ignoreTabletLayoutOffset} = props
    let rest = JsObject.omitBabelRest(props, ["children", "style", "ignoreTabletLayoutOffset"])
    let {isWithinOffsetView} = React.useContext(LayoutContext.scrollbarOffsetContext)
    let {gtMobile} = Ui.useBreakpoints()
    let {centerColumnOffset} = Ui.useLayoutBreakpoints()
    let {isWithinDialog} = DialogContext.useDialogContext()
    let {isWithinSplitView} = MessagesSplitViewContext.useIsWithinSplitView()
    let context = React.useMemo0(() => {LayoutContext.isWithinOffsetView: true})
    let offset =
      centerColumnOffset && !(ignoreTabletLayoutOffset->Option.getOr(false)) && !isWithinDialog
        ? LayoutConstants.centerColumnOffset
        : 0.
    let style = Style.Array([
      Ui.wFull,
      conditional(!isWithinSplitView, Ui.mxAuto),
      conditional(
        gtMobile,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(LayoutConstants.centerColumnWidth)}),
      ),
      conditional(!isWithinOffsetView && !isWithinSplitView, LayoutGeometry.offsetStyle(offset)),
      baseStyle(style),
    ])
    React.jsx(
      viewWithChildren,
      centerProps(
        {style: style},
        rest,
        {children: <OffsetProvider value=context>{children->Option.getUnsafe}</OffsetProvider>},
      ),
    )
  }

  let make = React.memo(make)
}

module ContentView = {
  type props = {
    ...ViewsTypes.scrollProps,
    centerContent?: bool,
    ignoreTabletLayoutOffset?: bool,
    automaticallyAdjustsScrollIndicatorInsets?: bool,
  }

  type scrollDefaults = {
    ref: option<ReactRef.t<NativeView.scrollView>>,
    id: string,
    centerContent: option<bool>,
    automaticallyAdjustsScrollIndicatorInsets: option<bool>,
    indicatorStyle: [#white | #black],
    scrollsToTop: option<bool>,
    style: Style.t,
    contentContainerStyle: Style.t,
  }

  type scrollRender = {...scrollDefaults, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external scrollView: React.component<scrollRender> = "ScrollView"

  @val @scope("Object")
  external scrollProps: (scrollDefaults, dict<unknown>, {children: React.element}) => scrollRender =
    "assign"

  @react.componentWithProps
  let make = (props: props) => {
    let {
      ?children,
      ?style,
      ?contentContainerStyle,
      ?centerContent,
      ?ignoreTabletLayoutOffset,
      ?automaticallyAdjustsScrollIndicatorInsets,
      ?ref,
    } = props
    let rest = JsObject.omitBabelRest(
      props,
      [
        "children",
        "style",
        "contentContainerStyle",
        "centerContent",
        "ignoreTabletLayoutOffset",
        "automaticallyAdjustsScrollIndicatorInsets",
        "ref",
      ],
    )
    let theme = Ui.useTheme()
    let {footerHeight} = ShellLayout.useShellLayout()
    let {isWithinSplitView} = MessagesSplitViewContext.useIsWithinSplitView()
    let {gtMobile} = Ui.useBreakpoints()
    let {isWithinDialog} = DialogContext.useDialogContext()
    let {isWithinOffsetView} = React.useContext(LayoutContext.scrollbarOffsetContext)
    let centerOnTablet = BreakpointsShared.shouldCenterNativeTabletContent({
      gtMobile,
      isWithinDialog,
      isWithinSplitView,
      isWithinOffsetView,
    })
    let withinContained = isWithinDialog || isWithinSplitView || isWithinOffsetView
    let usesSystemInsets = gtMobile && !withinContained
    let context = React.useMemo0(() => {LayoutContext.isWithinOffsetView: true})
    let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
      dict{"marginBottom": JsValue.toUnknown(footerHeight->Reanimated.get)},
    ))
    let style = Style.Array([
      Ui.wFull,
      animatedStyle,
      conditional(
        isWithinSplitView,
        Ui.web(
          Style.Object(
            dict{
              "flex": JsValue.toUnknown(1),
              "overflowY": JsValue.toUnknown("scroll"),
              "scrollbarWidth": JsValue.toUnknown("thin"),
              "scrollbarColor": JsValue.toUnknown(`${theme.palette->Ui.contrast100} transparent`),
            },
          ),
        ),
      ),
      baseStyle(style),
    ])
    let containerStyle = Style.Array([
      conditional(
        centerOnTablet,
        Style.Object(
          dict{
            "width": JsValue.toUnknown("100%"),
            "maxWidth": JsValue.toUnknown(LayoutConstants.centerColumnWidth),
            "alignSelf": JsValue.toUnknown("center"),
          },
        ),
      ),
      if centerOnTablet {
        switch centerContent {
        | Some(true) => Style.Array([Ui.flexGrow, Ui.justifyCenter])
        | Some(false) => Style.False
        | None => Style.Undefined
        }
      } else {
        Style.False
      },
      baseStyle(contentContainerStyle),
    ])
    let defaults = {
      ref,
      id: "content",
      centerContent: centerOnTablet ? Some(false) : centerContent,
      automaticallyAdjustsScrollIndicatorInsets: switch automaticallyAdjustsScrollIndicatorInsets {
      | Some(_) => automaticallyAdjustsScrollIndicatorInsets
      | None => usesSystemInsets || withinContained ? None : Some(false)
      },
      indicatorStyle: theme.scheme === #dark ? #white : #black,
      scrollsToTop: AppEnv.isIpad ? Some(false) : None,
      style,
      contentContainerStyle: containerStyle,
    }
    let content = AppEnv.isWeb
      ? <CenterView ?ignoreTabletLayoutOffset ?children />
      : children->Option.getUnsafe
    let rendered = React.jsx(scrollView, scrollProps(defaults, rest, {children: content}))
    AppEnv.isWeb ? rendered : <OffsetProvider value=context>{rendered}</OffsetProvider>
  }

  let make = React.memo(make)
}

let \"Screen" = ScreenView.make
let \"Center" = CenterView.make
let \"Content" = ContentView.make
let \"SCROLLBAR_OFFSET" = LayoutConstants.scrollbarOffset
let \"SCROLLBAR_OFFSET_POSITIVE" = LayoutConstants.scrollbarOffsetPositive
let \"BUTTON_VISUAL_ALIGNMENT_OFFSET" = LayoutConstants.buttonVisualAlignmentOffset
let \"HEADER_SLOT_SIZE" = LayoutConstants.headerSlotSize
let \"CENTER_COLUMN_OFFSET" = LayoutConstants.centerColumnOffset
let \"CENTER_COLUMN_WIDTH" = LayoutConstants.centerColumnWidth
let \"Header" = LayoutHeader.publicHeader
