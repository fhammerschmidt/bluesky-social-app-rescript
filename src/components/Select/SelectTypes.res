type root = RadixSelect.rootProps
type interaction = {hovered: bool, focused: bool, pressed: bool}

type nativeHost = {
  onPress: option<DialogTypes.openOptions> => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onPressIn: unit => unit,
  onPressOut: unit => unit,
  accessibilityLabel: string,
}

type webHost = {
  ...RadixSelect.triggerHost,
  onPress: unit => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onMouseEnter: unit => unit,
  onMouseLeave: unit => unit,
  accessibilityLabel: string,
}

@tag("IS_NATIVE")
type triggerChild =
  | @as(true) Native({control: DialogTypes.control, state: interaction, props: nativeHost})
  | @as(false) Web({state: interaction, props: webHost})

type trigger = {
  children: ReactElements.RenderChild.t<triggerChild>,
  hitSlop?: Null.t<NativeEvents.hitSlopInput>,
  label: string,
}

type value<'item> = {
  children?: 'item => React.element,
  placeholder?: string,
  style?: NativeStyle.t,
  webOverrideValue?: 'item,
}

type icon = {style?: NativeStyle.t}

type content<'item> = {
  label?: string,
  items: array<'item>,
  renderItem: ('item, int, Nullable.t<string>) => React.element,
  valueExtractor?: 'item => string,
}

type item = {
  ref?: ReactRef.t<Dom.element>,
  value: string,
  label: string,
  children: React.element,
  style?: NativeStyle.t,
}

type itemText = {children: React.element, style?: NativeStyle.t, emoji?: bool}
type itemIndicator = {icon?: TEMPLATE.icon}
type itemContext = {...interaction, selected: bool}
type empty = {}
@get external itemValue: 'item => string = "value"
@get external itemLabel: 'item => React.element = "label"
let styleOrUndefined = (style: option<NativeStyle.t>) => style->Option.getOr(NativeStyle.Undefined)
let whenStyle = (flag, style) => flag ? style : NativeStyle.False
@inline(never) let defaultValueExtractor = item => itemValue(item)
@inline(never) let defaultLabel = item => itemLabel(item)
