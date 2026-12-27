module Style = NativeStyle
type outerProps = {children: React.element}
type contentProps = {children?: React.element}
type logoProps = {}
type slotProps = LayoutHeaderUi.Slot.props

let \"Slot" = LayoutHeaderUi.Slot.make

module OuterInner = {
  @react.componentWithProps
  let make = ({children}: outerProps) => {
    let theme = RescriptUi.useTheme()
    let gutters = RescriptUi.useWideGutters((0., #wide))
    let hasTopInset = NativeSafeArea.useInsets().top > 0.
    <NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
        gutters,
        if AppEnv.isNative && hasTopInset {
          Style.Array([RescriptUi.pbXs, Style.Object(dict{"minHeight": JsValue.toUnknown(48.)})])
        } else {
          Style.Array([RescriptUi.pyXs, Style.Object(dict{"minHeight": JsValue.toUnknown(52.)})])
        },
        Style.Object(theme.atoms.border_contrast_low),
      ])}
    >
      {children}
    </NativeView>
  }
}

// Match the form's tablet column rather than positioning the back button at
// the far screen edge. The inner header reads the constrained breakpoint.
@react.componentWithProps
let \"Outer" = ({children}: outerProps) => {
  let {width} = NativeDimensions.useWindowDimensions()
  <AuthLayoutUi.BreakpointWidth value={Some(Math.min(width, HomeHeaderUi.centerColumnWidth))}>
    <NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.selfCenter,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(HomeHeaderUi.centerColumnWidth)}),
      ])}
    >
      <OuterInner>{children}</OuterInner>
    </NativeView>
  </AuthLayoutUi.BreakpointWidth>
}

module Logo = {
  @react.componentWithProps
  let make = (_: logoProps) => {
    let theme = RescriptUi.useTheme()
    <AuthLayoutUi.Logo fill=theme.palette.primary_500 style={Style.Array([RescriptUi.mxAuto])} />
  }
}

let \"Logo" = Logo.make

@react.componentWithProps
let \"Content" = ({?children}: contentProps) =>
  <NativeView
    style={Style.Array([
      RescriptUi.flex1,
      RescriptUi.justifyCenter,
      Style.Object(dict{"minHeight": JsValue.toUnknown(OnboardingLayoutUi.headerSlotSize)}),
    ])}
  >
    {AppEnv.isWeb ? children->Option.getOr(React.null) : <Logo />}
  </NativeView>

// Partial<ButtonProps> is a real open forwarding contract. Omit only the
// two handled fields, then preserve the remaining raw props and their order.
let \"BackButton" = React.component((props: dict<unknown>) => {
  let onPress = AuthLayoutUi.onPress(props)
  let style = AuthLayoutUi.style(props)
  let rest = FormControlProps.omit(props, ["onPress", "style"])
  let {translate: l} = Lingui.useLingui()
  let navigation = React.useContext(AuthLayoutNavigation.context)
  let onPressBack = event => {
    onPress->Option.forEach(callback => callback(event))
    if !AuthLayoutUi.defaultPrevented(event) {
      navigation->Null.toOption->Option.forEach(navigation => navigation.goBack()->ignore)
    }
  }
  <LayoutHeaderUi.Slot>
    {React.jsx(
      AuthLayoutUi.rawButton,
      FormControlProps.merge(
        dict{
          "label": JsValue.toUnknown(l(Lingui.msgTag`Go back`)),
          "onPress": JsValue.toUnknown(onPressBack),
          "size": JsValue.toUnknown("small"),
          "variant": JsValue.toUnknown("ghost"),
          "color": JsValue.toUnknown("secondary"),
          "shape": JsValue.toUnknown("round"),
          "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop30),
          "style": JsValue.toUnknown(
            Style.Array([
              Style.Object(
                dict{"marginLeft": JsValue.toUnknown(-HomeHeaderUi.buttonVisualAlignmentOffset)},
              ),
              RescriptUi.bgTransparent,
              style,
            ]),
          ),
        },
        rest,
        dict{
          "children": JsValue.toUnknown(
            <AuthLayoutUi.ButtonIcon
              icon=SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded" size=#lg
            />,
          ),
        },
      ),
    )}
  </LayoutHeaderUi.Slot>
})
