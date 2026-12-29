open DialogContentTypes
@module("#/alf") external flatten: array<Style.t> => Style.t = "flatten"
@get external themeName: RescriptUi.theme => [#light | #dark | #dim] = "name"
@module("#/alf") @scope(("atoms", "pr_md")) external paddingRight: float = "paddingRight"

module InnerView = {
  @react.componentWithProps
  let make = (
    {
      ?children,
      style: ?innerStyle,
      ?label,
      ?accessibilityLabelledBy,
      ?accessibilityDescribedBy,
      ?header,
      ?footer,
      ?contentContainerStyle,
    }: innerProps,
  ) => {
    let theme = RescriptUi.useTheme()
    let context = DialogContext.useDialogContext()
    let {gtMobile} = RescriptUi.useBreakpoints()
    let {reduceMotionEnabled} = RescriptUi.useA11y()
    RadixFocus.useFocusGuards()
    <RadixFocus.Scope loop=true asChild=true trapped=true>
      <NativeView.DialogSurface
        role=#dialog
        ariaRole=#dialog
        ariaLabel=label
        ariaLabelledBy=accessibilityLabelledBy
        ariaDescribedBy=accessibilityDescribedBy
        onClick=NativeEvents.stopPropagation
        onStartShouldSetResponder={_ => true}
        onTouchEnd=NativeEvents.stopPropagation
        style={flatten([
          RescriptUi.relative,
          RescriptUi.roundedXl,
          RescriptUi.wFull,
          RescriptUi.border,
          Style.Object(theme.atoms.bg),
          Style.Object(
            dict{
              "cursor": JsValue.toUnknown("default"),
              "maxWidth": JsValue.toUnknown(600.0),
              "borderColor": JsValue.toUnknown(RescriptUi.contrast200(theme.palette)),
              "shadowColor": JsValue.toUnknown(RescriptUi.black(theme.palette)),
              "shadowOpacity": JsValue.toUnknown(themeName(theme) === #light ? 0.1 : 0.4),
              "shadowRadius": JsValue.toUnknown(30.0),
            },
          ),
          whenStyle(!reduceMotionEnabled, RescriptUi.zoomFadeIn),
          style(innerStyle),
        ])}
      >
        <RadixFocus.DismissableLayer
          onInteractOutside=RadixFocus.DismissableLayer.preventDefault
          onFocusOutside=RadixFocus.DismissableLayer.preventDefault
          onDismiss={() =>
            if !context.preventDismiss {
              closeContext(context)
            }}
          style={Style.Object(
            dict{
              "height": JsValue.toUnknown("100%"),
              "display": JsValue.toUnknown("flex"),
              "flexDirection": JsValue.toUnknown("column"),
            },
          )}
        >
          {child(header)}
          <NativeView
            style={Style.Array([
              gtMobile ? RescriptUi.p2xl : RescriptUi.pXl,
              style(contentContainerStyle),
            ])}
          >
            {child(children)}
          </NativeView>
          {child(footer)}
        </RadixFocus.DismissableLayer>
      </NativeView.DialogSurface>
    </RadixFocus.Scope>
  }
}

// The web uses the outer scrolling container; the native-only ref is unused.
module ScrollableInnerView = InnerView

type flatDefaults = {ref: ReactRef.t<listMethods>, style: Style.t}
@module("react-native") external flat: React.component<flatDefaults> = "FlatList"
let webDialogHeight = "80vh"

module InnerFlatListView = {
  @react.componentWithProps
  let make = (props: flatProps<'a>) => {
    let {?ref} = props
    let ref = ref->Option.getOr(ReactRef.Null)
    let {?label, style: ?listStyle, ?webInnerStyle, ?webInnerContentContainerStyle, ?footer} = props
    let rest = JsObject.omitBabelRest(
      props,
      ["ref", "label", "style", "webInnerStyle", "webInnerContentContainerStyle", "footer"],
    )
    let {gtMobile} = RescriptUi.useBreakpoints()
    let flatProps = ObjectSpread.copyUpdate(
      (
        {
          ref,
          style: Style.Array([
            RescriptUi.hFull,
            gtMobile ? RescriptUi.px2xl : RescriptUi.pxXl,
            style(listStyle),
          ]),
        }: flatDefaults
      ),
      () => rest,
    )
    <InnerView
      ?label
      style={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.px0,
        RescriptUi.web(Style.Object(dict{"maxHeight": JsValue.toUnknown(webDialogHeight)})),
        style(webInnerStyle),
      ])}
      contentContainerStyle={Style.Array([
        RescriptUi.hFull,
        RescriptUi.px0,
        style(webInnerContentContainerStyle),
      ])}
    >
      {React.jsx(flat, flatProps)}
      {child(footer)}
    </InnerView>
  }
}

let \"InnerFlatList" = InnerFlatListView.make

module FlatListFooterView = {
  @react.componentWithProps
  let make = ({children, ?onLayout, ?border}: footerProps) => {
    let theme = RescriptUi.useTheme()
    <NativeView.DetailedStyledLayout
      ?onLayout
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.bottom0,
        RescriptUi.wFull,
        RescriptUi.z10,
        Style.Object(theme.atoms.bg),
        whenStyle(border->Option.getOr(true), RescriptUi.borderT),
        Style.Object(theme.atoms.border_contrast_low),
        RescriptUi.pxLg,
        RescriptUi.pyMd,
      ])}
    >
      {children}
    </NativeView.DetailedStyledLayout>
  }
}

module Button = {
  type props = {
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    onPress: unit => unit,
    disabled: bool,
    label: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module CloseView = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let context = DialogContext.useDialogContext()
    <NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.z10,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(RescriptUi.paddingTop(RescriptUi.ptMd)),
            "right": JsValue.toUnknown(paddingRight),
          },
        ),
      ])}
    >
      <Button
        size=#small
        variant=#ghost
        color=#secondary
        shape=#round
        onPress={() => closeContext(context)}
        disabled=context.preventDismiss
        label={translate(Lingui.msg({message: "Close active dialog"}))}
      >
        <ButtonIcon icon=SvgIconTimesLarge.\"TimesLarge_Stroke2_Corner0_Rounded" size=#md />
      </Button>
    </NativeView>
  }
}

module HandleView = {
  @react.componentWithProps
  let make = (_: handleProps) => React.null
}

let \"Input" = TextField.\"Input"
let \"ScrollableInner" = ScrollableInnerView.make
let \"Inner" = InnerView.make
let \"FlatListFooter" = FlatListFooterView.make
let \"Handle" = HandleView.make
let \"Close" = CloseView.make
