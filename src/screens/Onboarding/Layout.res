module U = OnboardingLayoutUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module NativeView = Bindings.NativeView
module View = NativeView
module LayoutView = NativeView.StyledLayout
module Dialog = NativeView.Dialog
module ScrollView = NativeView.LayoutScroll
module BackButton = U.BackButton
module DevButton = U.DevButton
module ButtonText = BadgeUi.ButtonText
module ButtonIcon = U.Icon

let columnWidth = 420.

type visibility = {
  subscribe: (unit => unit) => unit => unit,
  viewportTop: float,
  viewportBottom: float,
}

let scrollVisibilityContext = React.createContext((Null.null: Null.t<visibility>))
let controls = PortalUi.createGroup()
let headerSlot = PortalUi.createGroup()
let \"OnboardingControls" = controls
let \"OnboardingHeaderSlot" = headerSlot

module ControlsOutlet = {
  let make = controls.outlet
}

module HeaderOutlet = {
  let make = headerSlot.outlet
}

let useOnboardingScrollViewVisibility = (
  ref: React.ref<Nullable.t<NativeView.node>>,
  onVisible,
) => {
  let {subscribe, viewportTop, viewportBottom} = switch React.useContext(scrollVisibilityContext) {
  | Null.Value(context) => context
  | Null.Null =>
    JsError.throwWithMessage(
      "useOnboardingScrollViewVisibility must be used within Onboarding Layout",
    )
  }
  let checkVisibility = React.useCallback4(() => {
    switch ref.current {
    | Nullable.Value(node) =>
      NativeView.measureInWindow(node, (_x, y, _width, height) => {
        if height > 0. {
          let visibleHeight = Math.max(
            0.,
            Math.min(y +. height, viewportBottom) -. Math.max(y, viewportTop),
          )
          if visibleHeight /. height >= 0.5 {
            onVisible()
          }
        }
      })
    | _ => ()
    }
  }, (onVisible, ref, viewportBottom, viewportTop))
  React.useEffect2(() => {
    checkVisibility()
    Some(subscribe(checkVisibility))
  }, (checkVisibility, subscribe))
  checkVisibility
}

module HeaderSlot = {
  type props = {children?: React.element}

  let make = React.component((props: props) =>
    <View
      style={Style.Array([
        Style.Object(
          dict{
            "minHeight": V.toUnknown(U.headerSlotSize),
            "minWidth": V.toUnknown(U.headerSlotSize),
          },
        ),
      ])}
    >
      {props.children->Option.getOr(React.null)}
    </View>
  )
}

let clearButton = onboardDispatch =>
  <DevButton
    variant=#ghost
    color=#negative
    size=#tiny
    onPress={() => onboardDispatch(U.Skip({}))}
    label="Clear onboarding state"
  >
    <ButtonText>{React.string("[DEV] Clear")}</ButtonText>
  </DevButton>

let backButton = (~step, ~shape, ~label, ~dispatch) =>
  <BackButton
    key=step
    color=#secondary
    variant=#ghost
    shape
    size=#small
    label
    onPress={() => dispatch(State.Prev({}))}
  >
    <ButtonIcon icon=SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded" size=#lg />
  </BackButton>

type layoutProps = {children?: React.element}

let \"Layout" = React.component((props: layoutProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = Ui.useTheme()
  let insets = Bindings.NativeSafeArea.useInsets()
  let {gtPhone, gtMobile} = U.useBreakpoints()
  let {height: windowHeight} = Bindings.NativeDimensions.useWindowDimensions()
  let onboardDispatch = U.useOnboardingDispatch()
  let internal = State.useOnboardingInternalState()
  let {state, dispatch} = internal
  let scrollview = React.useRef((Nullable.null: Nullable.t<NativeView.scrollView>))
  let prevActiveStep = React.useRef(state.activeStep)
  React.useEffect1(() => {
    if state.activeStep !== prevActiveStep.current {
      prevActiveStep.current = state.activeStep
      switch scrollview.current {
      | Nullable.Value(scroll) => NativeView.scrollToY(scroll, {y: 0., animated: false})
      | _ => ()
      }
    }
    None
  }, [state])
  let dialogLabel = l(Lingui.msgTag`Set up your account`)
  let (headerHeight, setHeaderHeight) = Bindings.ReactState.useFloatState(0.)
  let (footerHeight, setFooterHeight) = Bindings.ReactState.useFloatState(0.)
  let visibilityListenersRef = React.useRef(Set.make())
  let subscribeToScroll = React.useCallback0(listener => {
    visibilityListenersRef.current->Set.add(listener)
    () => visibilityListenersRef.current->Set.delete(listener)->ignore
  })
  let visibility = React.useMemo5(() => {
    subscribe: subscribeToScroll,
    viewportTop: gtMobile ? 0. : headerHeight,
    viewportBottom: windowHeight -. footerHeight,
  }, (footerHeight, gtMobile, headerHeight, subscribeToScroll, windowHeight))
  let onScroll = () => visibilityListenersRef.current->Set.forEach(listener => listener())
  let onHeaderLayout = (event: Bindings.NativeEvents.sizeEvent) =>
    setHeaderHeight(event.nativeEvent["layout"].height)
  let onFooterLayout = (event: Bindings.NativeEvents.sizeEvent) =>
    setFooterHeight(event.nativeEvent["layout"].height)
  let positioned = U.isWeb ? U.fixed : Ui.absolute
  let maxWidth = Style.Object(dict{"maxWidth": V.toUnknown(columnWidth)})
  let contentWidth = U.isWeb || gtPhone ? maxWidth : Style.False
  let canGoBack = (internal->State.progress).canGoBack
  let edgeStyle = Style.Object(
    dict{"bottom": V.toUnknown(0), "left": V.toUnknown(0), "right": V.toUnknown(0)},
  )
  <Dialog
    ariaModal=true
    role=#dialog
    ariaRole=#dialog
    ariaLabel=dialogLabel
    accessibilityLabel=dialogLabel
    accessibilityHint={l(Lingui.msgTag`Customizes your Bluesky experience`)}
    style={Style.Array([positioned, U.inset0, Ui.flex1, Style.Object(t.atoms.bg)])}
  >
    {if !gtMobile {
      <LayoutView
        onLayout=onHeaderLayout
        style={Style.Array([
          Ui.web(U.fixed),
          Ui.native(Ui.absolute),
          U.top0,
          U.left0,
          U.right0,
          Ui.flexRow,
          Ui.wFull,
          Ui.justifyCenter,
          Ui.z20,
          U.pxXl,
          Style.Object(
            dict{"paddingTop": V.toUnknown(U.webNumber(U.spaceLg)->Option.getOr(0.) +. insets.top)},
          ),
          Ui.native(
            Style.Array([
              Style.Object(t.atoms.bg),
              Ui.pbXs,
              Style.Object(dict{"minHeight": V.toUnknown(48.)}),
            ]),
          ),
          Ui.web(U.pointerEventsBoxNone),
        ])}
      >
        <View
          style={Style.Array([
            Ui.wFull,
            Ui.alignCenter,
            Ui.flexRow,
            U.justifyBetween,
            contentWidth,
            Ui.web(U.pointerEventsBoxNone),
          ])}
        >
          <HeaderSlot>
            {canGoBack
              ? backButton(
                  ~step=state.activeStep :> string,
                  ~shape=#round,
                  ~label=l(Lingui.msgTag`Go back to previous step`),
                  ~dispatch,
                )
              : React.null}
          </HeaderSlot>
          {U.isInternal ? clearButton(onboardDispatch) : React.null}
          <HeaderSlot>
            <HeaderOutlet />
          </HeaderSlot>
        </View>
      </LayoutView>
    } else if U.isInternal {
      <View
        style={Style.Array([
          Ui.absolute,
          Ui.alignCenter,
          Ui.z10,
          Style.Object(
            dict{"top": V.toUnknown(0), "left": V.toUnknown(0), "right": V.toUnknown(0)},
          ),
        ])}
      >
        {clearButton(onboardDispatch)}
      </View>
    } else {
      React.null
    }}
    <ScrollView
      ref=scrollview
      onScroll
      scrollEventThrottle=100.
      style={Style.Array([U.hFull, Ui.wFull])}
      contentContainerStyle={Style.Object(
        dict{
          "borderWidth": V.toUnknown(0),
          "minHeight": V.toUnknown("100%"),
          "paddingTop": V.toUnknown(gtMobile ? 40. : headerHeight),
          "paddingBottom": V.toUnknown(footerHeight),
        },
      )}
      showsVerticalScrollIndicator={!U.isAndroid}
      scrollIndicatorInsets={{bottom: footerHeight -. insets.bottom}}
      dataSet={{stableGutters: 1}}
      centerContent=gtMobile
    >
      <View style={Style.Array([Ui.flexRow, Ui.justifyCenter, gtMobile ? U.px5xl : U.pxXl])}>
        <View style={Style.Array([Ui.flex1, contentWidth])}>
          <View style={Style.Array([Ui.wFull, U.pyMd])}>
            {React.jsx(
              React.Context.provider(scrollVisibilityContext),
              {value: Null.make(visibility), children: props.children->Option.getOr(React.null)},
            )}
          </View>
        </View>
      </View>
    </ScrollView>
    <LayoutView
      onLayout=onFooterLayout
      style={Style.Array([
        positioned,
        edgeStyle,
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms.border_contrast_low),
        U.borderT,
        Ui.alignCenter,
        gtMobile ? U.px5xl : U.pxXl,
        U.isWeb
          ? U.py2xl
          : Style.Object(
              dict{
                "paddingTop": V.toUnknown(U.spaceMd),
                "paddingBottom": V.toUnknown(insets.bottom +. U.spaceMd),
              },
            ),
      ])}
    >
      <View
        style={Style.Array([
          Ui.wFull,
          maxWidth,
          gtMobile ? Style.Array([Ui.flexRow, U.justifyBetween, Ui.alignCenter]) : Style.False,
        ])}
      >
        {if gtMobile {
          canGoBack
            ? backButton(
                ~step=state.activeStep :> string,
                ~shape=#square,
                ~label=l(Lingui.msgTag`Go back to previous step`),
                ~dispatch,
              )
            : <View style={Style.Object(dict{"height": V.toUnknown(33.)})} />
        } else {
          React.null
        }}
        <ControlsOutlet />
      </View>
    </LayoutView>
  </Dialog>
})

type emptyProps = {key?: string}

let \"OnboardingPosition" = React.component((_props: emptyProps) => {
  let state = State.useOnboardingInternalState()->State.progress
  let t = Ui.useTheme()
  <Ui.Text
    style={Style.Array([Ui.textSm, Ui.fontMedium, Style.Object(t.atoms.text_contrast_medium)])}
  >
    {Lingui.trans(
      Lingui.msg({
        message: Lingui.macroTemplate`Step ${Lingui.Number(
          Int.toFloat(state.activeStepIndex + 1),
        )} of ${Lingui.Number(Int.toFloat(state.totalSteps))}`,
      }),
    )}
  </Ui.Text>
})

type textProps = {children?: React.element, style?: Style.t}

let \"OnboardingTitleText" = React.component((props: textProps) =>
  <Ui.Text
    style={Style.Array([
      U.text3xl,
      U.fontBold,
      Ui.leadingSnug,
      props.style->Option.getOr(Style.Undefined),
    ])}
  >
    {props.children->Option.getOr(React.null)}
  </Ui.Text>
)

let \"OnboardingDescriptionText" = React.component((props: textProps) => {
  let t = Ui.useTheme()
  <U.P
    style={Style.Array([
      Ui.textMd,
      Ui.leadingSnug,
      Style.Object(t.atoms.text_contrast_medium),
      props.style->Option.getOr(Style.Undefined),
    ])}
  >
    {props.children->Option.getOr(React.null)}
  </U.P>
})
