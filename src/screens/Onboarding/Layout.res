module LayoutUi = OnboardingLayoutUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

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
  ref: React.ref<Nullable.t<Bindings.NativeView.node>>,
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
      Bindings.NativeView.measureInWindow(node, (_x, y, _width, height) => {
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
    <Bindings.NativeView
      style={Style.Array([
        Style.Object(
          dict{
            "minHeight": Bindings.JsValue.toUnknown(LayoutUi.headerSlotSize),
            "minWidth": Bindings.JsValue.toUnknown(LayoutUi.headerSlotSize),
          },
        ),
      ])}
    >
      {props.children->Option.getOr(React.null)}
    </Bindings.NativeView>
  )
}

let clearButton = onboardDispatch =>
  <LayoutUi.DevButton
    variant=#ghost
    color=#negative
    size=#tiny
    onPress={() => onboardDispatch(LayoutUi.Skip({}))}
    label="Clear onboarding state"
  >
    <BadgeUi.ButtonText>{React.string("[DEV] Clear")}</BadgeUi.ButtonText>
  </LayoutUi.DevButton>

let backButton = (~step, ~shape, ~label, ~dispatch) =>
  <LayoutUi.BackButton
    key=step
    color=#secondary
    variant=#ghost
    shape
    size=#small
    label
    onPress={() => dispatch(State.Prev({}))}
  >
    <LayoutUi.Icon icon=SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded" size=#lg />
  </LayoutUi.BackButton>

type layoutProps = {children?: React.element}

let \"Layout" = React.component((props: layoutProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let insets = Bindings.NativeSafeArea.useInsets()
  let {gtPhone, gtMobile} = LayoutUi.useBreakpoints()
  let {height: windowHeight} = Bindings.NativeDimensions.useWindowDimensions()
  let onboardDispatch = LayoutUi.useOnboardingDispatch()
  let internal = State.useOnboardingInternalState()
  let {state, dispatch} = internal
  let scrollview = React.useRef((Nullable.null: Nullable.t<Bindings.NativeView.scrollView>))
  let prevActiveStep = React.useRef(state.activeStep)
  React.useEffect1(() => {
    if state.activeStep !== prevActiveStep.current {
      prevActiveStep.current = state.activeStep
      switch scrollview.current {
      | Nullable.Value(scroll) => Bindings.NativeView.scrollToY(scroll, {y: 0., animated: false})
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
  let positioned = LayoutUi.isWeb ? LayoutUi.fixed : RescriptUi.absolute
  let maxWidth = Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(columnWidth)})
  let contentWidth = LayoutUi.isWeb || gtPhone ? maxWidth : Style.False
  let canGoBack = (internal->State.progress).canGoBack
  let edgeStyle = Style.Object(
    dict{
      "bottom": Bindings.JsValue.toUnknown(0),
      "left": Bindings.JsValue.toUnknown(0),
      "right": Bindings.JsValue.toUnknown(0),
    },
  )
  <Bindings.NativeView.Dialog
    ariaModal=true
    role=#dialog
    ariaRole=#dialog
    ariaLabel=dialogLabel
    accessibilityLabel=dialogLabel
    accessibilityHint={l(Lingui.msgTag`Customizes your Bluesky experience`)}
    style={Style.Array([positioned, LayoutUi.inset0, RescriptUi.flex1, Style.Object(t.atoms.bg)])}
  >
    {if !gtMobile {
      <Bindings.NativeView.StyledLayout
        onLayout=onHeaderLayout
        style={Style.Array([
          RescriptUi.web(LayoutUi.fixed),
          RescriptUi.native(RescriptUi.absolute),
          LayoutUi.top0,
          LayoutUi.left0,
          LayoutUi.right0,
          RescriptUi.flexRow,
          RescriptUi.wFull,
          RescriptUi.justifyCenter,
          RescriptUi.z20,
          LayoutUi.pxXl,
          Style.Object(
            dict{
              "paddingTop": Bindings.JsValue.toUnknown(
                LayoutUi.webNumber(LayoutUi.spaceLg)->Option.getOr(0.) +. insets.top,
              ),
            },
          ),
          RescriptUi.native(
            Style.Array([
              Style.Object(t.atoms.bg),
              RescriptUi.pbXs,
              Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(48.)}),
            ]),
          ),
          RescriptUi.web(LayoutUi.pointerEventsBoxNone),
        ])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.alignCenter,
            RescriptUi.flexRow,
            LayoutUi.justifyBetween,
            contentWidth,
            RescriptUi.web(LayoutUi.pointerEventsBoxNone),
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
          {LayoutUi.isInternal ? clearButton(onboardDispatch) : React.null}
          <HeaderSlot>
            <HeaderOutlet />
          </HeaderSlot>
        </Bindings.NativeView>
      </Bindings.NativeView.StyledLayout>
    } else if LayoutUi.isInternal {
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.alignCenter,
          RescriptUi.z10,
          Style.Object(
            dict{
              "top": Bindings.JsValue.toUnknown(0),
              "left": Bindings.JsValue.toUnknown(0),
              "right": Bindings.JsValue.toUnknown(0),
            },
          ),
        ])}
      >
        {clearButton(onboardDispatch)}
      </Bindings.NativeView>
    } else {
      React.null
    }}
    <Bindings.NativeView.LayoutScroll
      ref=scrollview
      onScroll
      scrollEventThrottle=100.
      style={Style.Array([LayoutUi.hFull, RescriptUi.wFull])}
      contentContainerStyle={Style.Object(
        dict{
          "borderWidth": Bindings.JsValue.toUnknown(0),
          "minHeight": Bindings.JsValue.toUnknown("100%"),
          "paddingTop": Bindings.JsValue.toUnknown(gtMobile ? 40. : headerHeight),
          "paddingBottom": Bindings.JsValue.toUnknown(footerHeight),
        },
      )}
      showsVerticalScrollIndicator={!LayoutUi.isAndroid}
      scrollIndicatorInsets={{bottom: footerHeight -. insets.bottom}}
      dataSet={{stableGutters: 1}}
      centerContent=gtMobile
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.justifyCenter,
          gtMobile ? LayoutUi.px5xl : LayoutUi.pxXl,
        ])}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.flex1, contentWidth])}>
          <Bindings.NativeView style={Style.Array([RescriptUi.wFull, LayoutUi.pyMd])}>
            {React.jsx(
              React.Context.provider(scrollVisibilityContext),
              {value: Null.make(visibility), children: props.children->Option.getOr(React.null)},
            )}
          </Bindings.NativeView>
        </Bindings.NativeView>
      </Bindings.NativeView>
    </Bindings.NativeView.LayoutScroll>
    <Bindings.NativeView.StyledLayout
      onLayout=onFooterLayout
      style={Style.Array([
        positioned,
        edgeStyle,
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms.border_contrast_low),
        LayoutUi.borderT,
        RescriptUi.alignCenter,
        gtMobile ? LayoutUi.px5xl : LayoutUi.pxXl,
        LayoutUi.isWeb
          ? LayoutUi.py2xl
          : Style.Object(
              dict{
                "paddingTop": Bindings.JsValue.toUnknown(LayoutUi.spaceMd),
                "paddingBottom": Bindings.JsValue.toUnknown(insets.bottom +. LayoutUi.spaceMd),
              },
            ),
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          maxWidth,
          gtMobile
            ? Style.Array([RescriptUi.flexRow, LayoutUi.justifyBetween, RescriptUi.alignCenter])
            : Style.False,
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
            : <Bindings.NativeView
                style={Style.Object(dict{"height": Bindings.JsValue.toUnknown(33.)})}
              />
        } else {
          React.null
        }}
        <ControlsOutlet />
      </Bindings.NativeView>
    </Bindings.NativeView.StyledLayout>
  </Bindings.NativeView.Dialog>
})

type emptyProps = {key?: string}

let \"OnboardingPosition" = React.component((_props: emptyProps) => {
  let state = State.useOnboardingInternalState()->State.progress
  let t = RescriptUi.useTheme()
  <RescriptUi.Text
    style={Style.Array([
      RescriptUi.textSm,
      RescriptUi.fontMedium,
      Style.Object(t.atoms.text_contrast_medium),
    ])}
  >
    {Lingui.trans(
      Lingui.msg({
        message: Lingui.macroTemplate`Step ${Lingui.Number(
          Int.toFloat(state.activeStepIndex + 1),
        )} of ${Lingui.Number(Int.toFloat(state.totalSteps))}`,
      }),
    )}
  </RescriptUi.Text>
})

type textProps = {children?: React.element, style?: Style.t}

let \"OnboardingTitleText" = React.component((props: textProps) =>
  <RescriptUi.Text
    style={Style.Array([
      LayoutUi.text3xl,
      LayoutUi.fontBold,
      RescriptUi.leadingSnug,
      props.style->Option.getOr(Style.Undefined),
    ])}
  >
    {props.children->Option.getOr(React.null)}
  </RescriptUi.Text>
)

let \"OnboardingDescriptionText" = React.component((props: textProps) => {
  let t = RescriptUi.useTheme()
  <LayoutUi.P
    style={Style.Array([
      RescriptUi.textMd,
      RescriptUi.leadingSnug,
      Style.Object(t.atoms.text_contrast_medium),
      props.style->Option.getOr(Style.Undefined),
    ])}
  >
    {props.children->Option.getOr(React.null)}
  </LayoutUi.P>
})
