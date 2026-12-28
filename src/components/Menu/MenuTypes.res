module Style = NativeStyle
type context = {control: DialogTypes.control}
type itemContext = {disabled: bool, destructive: bool}
type rootProps = {children?: React.element, control?: DialogTypes.control}

type outerProps = {
  children?: React.element,
  style?: Style.t,
  showCancel?: bool,
  popover?: DialogTypes.popover,
  onCloseAutoFocus?: NativeWeb.focusEvent => unit,
}

type state = {hovered: bool, focused: bool, pressed: bool}

// Open foreign Pressable/Radix props are preserved by the trigger. These are
// the common typed fields and the known platform-specific host attributes.
type triggerHostCommon = {
  ref: ReactRef.t<NativeView.node>,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onPressIn?: unit => unit,
  onPressOut?: unit => unit,
  onMouseEnter?: unit => unit,
  onMouseLeave?: unit => unit,
  accessibilityHint: option<string>,
  accessibilityLabel: string,
  accessibilityRole: string,
  id?: string,
  @as("type") buttonType?: [#button],
  disabled?: bool,
  @as("data-disabled") dataDisabled?: bool,
  @as("data-state") dataState?: string,
  @as("aria-controls") ariaControls?: string,
  @as("aria-haspopup") ariaHasPopup?: bool,
  @as("aria-expanded") ariaExpanded?: bool,
}

type nativeTriggerHostProps = {
  ...triggerHostCommon,
  onPress: NativeEvents.gestureResponderEvent => unit,
}

type webTriggerHostProps = {...triggerHostCommon, onPress: unit => unit}

@tag("IS_NATIVE")
type triggerChild =
  | @as(true) Native({control: DialogTypes.control, state: state, props: nativeTriggerHostProps})
  | @as(false) Web({control: DialogTypes.control, state: state, props: webTriggerHostProps})

type triggerProps = {
  children: triggerChild => React.element,
  label: string,
  hint?: string,
  role?: string,
}

type itemProps = {
  children?: React.element,
  label: string,
  style?: Style.t,
  onPress: NativeEvents.gestureResponderEvent => unit,
  destructive?: bool,
  disabled?: bool,
  href?: string,
  testID?: string,
  onPressIn?: NativeEvents.gestureResponderEvent => unit,
  onPressOut?: NativeEvents.gestureResponderEvent => unit,
  onLongPress?: NativeEvents.gestureResponderEvent => unit,
  accessibilityRole?: string,
  accessibilityHint?: string,
  accessibilityState?: NativeEvents.accessibilityState,
  accessible?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
}

type itemTextProps = {children?: React.element, style?: Style.t}
type groupProps = {children?: React.element, style?: Style.t}
type fillProps = {disabled: bool}

type itemIconProps = {
  icon: TEMPLATE.icon,
  position?: [#left | #right],
  fill?: fillProps => string,
  children?: React.element,
}

type itemRadioProps = {selected: bool}
type containerItemProps = {children: React.element, style?: Style.t}
type labelProps = {children: React.element, style?: Style.t}

let styleOrUndefined = style => style->Option.getOr(Style.Undefined)
let isRestDisabled = rest => rest->Dict.get("disabled")->Option.mapOr(false, JsValue.isTruthy)
let children = value => value->Option.getOr(ReactElements.undefined)

let iconColor = (theme: RescriptUi.theme, context: itemContext, fill) =>
  switch fill {
  | Some(fill) => fill({disabled: context.disabled})
  | None if context.disabled => RescriptUi.color(RescriptUi.textContrastLow(theme.atoms))
  | None if context.destructive => RescriptUi.negative500(theme.palette)
  | None => RescriptUi.color(theme.atoms.text_contrast_medium)
  }

let textColor = (theme: RescriptUi.theme, context: itemContext) => [
  context.destructive
    ? Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.negative500(theme.palette))})
    : Style.False,
  context.disabled ? Style.Object(RescriptUi.textContrastLow(theme.atoms)) : Style.False,
]

module RadioView = {
  @react.componentWithProps
  let make = ({selected}: itemRadioProps) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
        RescriptUi.roundedFull,
        Style.Object(RescriptUi.borderContrastHigh(theme.atoms)),
        Style.Object(
          dict{
            "borderWidth": JsValue.toUnknown(1.),
            "height": JsValue.toUnknown(20.),
            "width": JsValue.toUnknown(20.),
          },
        ),
      ])}
    >
      {selected
        ? <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.roundedFull,
              Style.Object(dict{"height": JsValue.toUnknown(14.), "width": JsValue.toUnknown(14.)}),
              Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_500)}),
            ])}
          />
        : React.null}
    </NativeView>
  }
}
