module Style = NativeStyle
module Ui = RescriptUi

let conditional = (enabled, style) => enabled ? style : Style.False
let minHeight = height => Style.Object(dict{"minHeight": JsValue.toUnknown(height)})
let hitSlop: NativeEvents.hitSlop = {top: 30., bottom: 10., left: 30., right: 30.}

module HeaderSurface = {
  type props = {
    ref?: React.ref<Nullable.t<NativeView.node>>,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module OuterView = {
  type props = {
    children: React.element,
    noBottomBorder?: bool,
    headerRef?: React.ref<Nullable.t<NativeView.node>>,
    sticky?: bool,
  }

  @react.componentWithProps
  let make = ({children, ?noBottomBorder, ?headerRef, ?sticky}: props) => {
    let theme = Ui.useTheme()
    let gutters = Ui.useBaseGutters((0., #base))
    let {gtMobile} = Ui.useBreakpoints()
    let {isWithinOffsetView} = React.useContext(LayoutContext.scrollbarOffsetContext)
    let {centerColumnOffset} = Ui.useLayoutBreakpoints()
    let {isWithinSplitView, isWithinLeftPanel} = MessagesSplitViewContext.useIsWithinSplitView()
    let hasTopInset = NativeSafeArea.useInsets().top > 0.
    let style = Style.Array([
      Ui.wFull,
      conditional(!(noBottomBorder->Option.getOr(false)), Ui.borderB),
      Ui.flexRow,
      Ui.alignCenter,
      Ui.gapSm,
      if sticky->Option.getOr(true) {
        Ui.web(
          Style.Array([
            Ui.sticky,
            Style.Object(dict{"top": JsValue.toUnknown(0.)}),
            Ui.z10,
            Style.Object(theme.atoms.bg),
          ]),
        )
      } else {
        Style.False
      },
      isWithinLeftPanel ? Ui.pxLg : gutters,
      Ui.platform({
        native: hasTopInset
          ? Style.Array([Ui.pbXs, minHeight(48.)])
          : Style.Array([Ui.pyXs, minHeight(52.)]),
        web: Style.Array([Ui.pyXs, minHeight(52.)]),
      }),
      Style.Object(theme.atoms.border_contrast_low),
      conditional(
        gtMobile,
        Style.Array([
          Ui.mxAuto,
          Style.Object(dict{"maxWidth": JsValue.toUnknown(LayoutConstants.centerColumnWidth)}),
        ]),
      ),
      conditional(
        !isWithinOffsetView && !isWithinSplitView,
        LayoutGeometry.offsetStyle(centerColumnOffset ? LayoutConstants.centerColumnOffset : 0.),
      ),
    ])
    <HeaderSurface ref=?headerRef style>{children}</HeaderSurface>
  }
}

type alignment = [#platform | #left]
let alignmentContext: React.Context.t<alignment> = React.createContext(#platform)
ReactState.setContextDisplayName(alignmentContext, "AlignmentContext")

module AlignmentProvider = {
  let make = React.Context.provider(alignmentContext)
}

module ContentView = {
  type props = {children?: React.element, align?: alignment}

  @react.componentWithProps
  let make = ({?children, ?align}: props) => {
    let align = align->Option.getOr(#platform)
    <NativeView
      style={Style.Array([
        Ui.flex1,
        Ui.justifyCenter,
        conditional(AppEnv.isIos && align === #platform, Ui.alignCenter),
        minHeight(LayoutConstants.headerSlotSize),
      ])}
    >
      <AlignmentProvider value=align>{children->Option.getUnsafe}</AlignmentProvider>
    </NativeView>
  }
}

module SlotView = {
  type props = {children?: React.element}

  @react.componentWithProps
  let make = ({?children}: props) =>
    <NativeView
      style={Style.Array([
        Ui.z50,
        Style.Object(dict{"width": JsValue.toUnknown(LayoutConstants.headerSlotSize)}),
      ])}
    >
      {children->Option.getUnsafe}
    </NativeView>
}

module Button = {
  type defaults<'event> = {
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round | #square],
    onPress: 'event => unit,
    hitSlop: NativeEvents.hitSlop,
    style: Style.t,
  }

  type props<'event> = {...defaults<'event>, children: React.element}
  @module("#/components/Button") external make: React.component<props<'event>> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

let alignmentOffset = Style.Object(
  dict{"marginLeft": JsValue.toUnknown(-LayoutConstants.buttonVisualAlignmentOffset)},
)

type backProps = {
  onPress?: NativeEvents.gestureResponderEvent => unit,
  style?: Style.t,
  label?: string,
  accessibilityHint?: string,
  testID?: string,
  disabled?: bool,
}

@val @scope("Object")
external buttonProps: (
  Button.defaults<NativeEvents.gestureResponderEvent>,
  dict<unknown>,
  {children: React.element},
) => Button.props<NativeEvents.gestureResponderEvent> = "assign"

module BackButtonView = {
  @react.componentWithProps
  let make = (props: backProps) => {
    let {?onPress, ?style} = props
    let rest = JsObject.omitBabelRest(props, ["onPress", "style"])
    let {translate} = Lingui.useLingui()
    let navigation = ReactNavigation.useNavigation()
    let onPressBack = React.useCallback2(event => {
      onPress->Option.forEach(press => press(event))
      if !NativeEvents.defaultPrevented(event) {
        if ReactNavigation.canGoBack(navigation) {
          ReactNavigation.goBack(navigation)
        } else {
          ReactNavigation.dispatch(
            navigation,
            NavigationActions.getHomeNavigationAction(
              Some(ReactNavigation.getState(navigation)),
              Some(#navigate),
            ),
          )
        }
      }
    }, (onPress, navigation))
    let children = <ButtonIcon icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} size=#lg />
    <SlotView>
      {React.jsx(
        Button.make,
        buttonProps(
          {
            label: translate(Lingui.msgTag`Go back`),
            size: #small,
            variant: #ghost,
            color: #secondary,
            shape: #round,
            onPress: onPressBack,
            hitSlop,
            style: Style.Array([
              alignmentOffset,
              Ui.bgTransparent,
              style->Option.getOr(Style.Undefined),
            ]),
          },
          rest,
          {children: children},
        ),
      )}
    </SlotView>
  }
}

type navClick = {item: [#menu], surface: [#topBar]}
@send external navClick: (PostUi.analytics, [#"nav:click"], navClick) => unit = "metric"

module MenuButtonView = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let setDrawerOpen = DrawerOpen.useSetDrawerOpen()
    let {gtMobile} = Ui.useBreakpoints()
    let onPress = React.useCallback2(() => {
      navClick(analytics, #"nav:click", {item: #menu, surface: #topBar})
      NativeApi.Keyboard.dismiss()
      setDrawerOpen(true)
    }, (setDrawerOpen, analytics))
    gtMobile
      ? React.null
      : <SlotView>
          <Button
            label={translate(Lingui.msgTag`Open drawer menu`)}
            size=#small
            variant=#ghost
            color=#secondary
            shape=#square
            onPress
            hitSlop
            style={Style.Array([alignmentOffset, Ui.bgTransparent])}
          >
            <ButtonIcon icon={SvgIconMenu.\"Menu_Stroke2_Corner0_Rounded"} size=#lg />
          </Button>
        </SlotView>
  }
}

module TitleTextView = {
  type props = {children: React.element, style?: Style.t}

  @react.componentWithProps
  let make = ({children, ?style}: props) => {
    let {gtMobile} = Ui.useBreakpoints()
    let {isWithinLeftPanel} = MessagesSplitViewContext.useIsWithinSplitView()
    let align = React.useContext(alignmentContext)
    <Ui.Text
      style={Style.Array([
        isWithinLeftPanel
          ? Style.Array([Ui.textXl, Ui.fontBold])
          : Style.Array([Ui.textLg, Ui.fontSemiBold]),
        Ui.leadingTight,
        conditional(AppEnv.isIos && align === #platform, Ui.textCenter),
        conditional(gtMobile, Ui.textXl),
        style->Option.getOr(Style.Undefined),
      ])}
      numberOfLines=2.
      emoji=true
      maxFontSizeMultiplier=2.
    >
      {children}
    </Ui.Text>
  }
}

module SubtitleTextView = {
  type props = {children: React.element}

  @react.componentWithProps
  let make = ({children}: props) => {
    let theme = Ui.useTheme()
    let align = React.useContext(alignmentContext)
    <Ui.Text
      style={Style.Array([
        Ui.textSm,
        Ui.leadingSnug,
        conditional(AppEnv.isIos && align === #platform, Ui.textCenter),
        Style.Object(theme.atoms.text_contrast_medium),
      ])}
      numberOfLines=1.
    >
      {children}
    </Ui.Text>
  }
}

let \"Outer" = OuterView.make
let \"Content" = ContentView.make
let \"Slot" = SlotView.make
let \"BackButton" = BackButtonView.make
let \"MenuButton" = MenuButtonView.make
let \"TitleText" = TitleTextView.make
let \"SubtitleText" = SubtitleTextView.make

type header = {
  @as("Outer") outer: React.component<OuterView.props>,
  @as("Content") content: React.component<ContentView.props>,
  @as("Slot") slot: React.component<SlotView.props>,
  @as("BackButton") backButton: React.component<backProps>,
  @as("MenuButton") menuButton: React.component<MenuButtonView.props>,
  @as("TitleText") titleText: React.component<TitleTextView.props>,
  @as("SubtitleText") subtitleText: React.component<SubtitleTextView.props>,
}

let publicHeader = {
  outer: OuterView.make,
  content: ContentView.make,
  slot: SlotView.make,
  backButton: BackButtonView.make,
  menuButton: MenuButtonView.make,
  titleText: TitleTextView.make,
  subtitleText: SubtitleTextView.make,
}
