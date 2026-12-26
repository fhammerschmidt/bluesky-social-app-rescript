module Style = NativeStyle

type state = {
  name: string,
  selected: bool,
  disabled: bool,
  isInvalid: bool,
  hovered: bool,
  pressed: bool,
  focused: bool,
}

let itemContext = React.createContext({
  name: "",
  selected: false,
  disabled: false,
  isInvalid: false,
  hovered: false,
  pressed: false,
  focused: false,
})

ReactState.setContextDisplayName(itemContext, "ToggleItemContext")
let useItemContext = () => React.useContext(itemContext)

type props = {
  children: ReactElements.RenderChild.t<state>,
  name: string,
  label: string,
  value?: bool,
  disabled?: bool,
  onChange?: bool => unit,
  isInvalid?: bool,
  style?: Style.t,
  @as("type") kind?: ToggleGroup.mode,
  highlightRow?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
  testID?: string,
}

@get external rawChildren: props => ReactElements.RenderChild.t<state> = "children"
@get external rawName: props => string = "name"
@get external rawValue: props => option<bool> = "value"
@get external rawDisabled: props => option<bool> = "disabled"
@get external rawOnChange: props => Nullable.t<bool => unknown> = "onChange"
@get external rawInvalid: props => Nullable.t<bool> = "isInvalid"
@get external rawStyle: props => Style.t = "style"
@get external rawKind: props => option<ToggleGroup.mode> = "type"
@get external rawLabel: props => string = "label"
@get external rawHighlight: props => Nullable.t<bool> = "highlightRow"
@get external groupValues: ToggleGroup.context => array<string> = "values"
@get external groupMode: ToggleGroup.context => ToggleGroup.mode = "type"
@get external groupDisabled: ToggleGroup.context => bool = "disabled"

@get
external groupSetFieldValue: ToggleGroup.context => ToggleGroup.fieldChange => unit =
  "setFieldValue"

@get external groupLimitReached: ToggleGroup.context => bool = "maxSelectionsReached"
@get external interactionState: UseInteractionState.interaction => bool = "state"
@get external interactionEnter: UseInteractionState.interaction => unit => unit = "onIn"
@get external interactionExit: UseInteractionState.interaction => unit => unit = "onOut"
@module("#/env") external isNative: bool = "IS_NATIVE"
type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external toggleHaptic: (haptics, bool) => unknown = "toggle"

let excluded = [
  "children",
  "name",
  "value",
  "disabled",
  "onChange",
  "isInvalid",
  "style",
  "type",
  "label",
  "highlightRow",
]

let \"Item" = React.component(@directive("'use no memo'") (props: props) => {
  let (
    children,
    name,
    value,
    itemDisabled,
    onChange,
    isInvalid,
    style,
    kind,
    label,
    highlightRow,
    rest,
  ) = React.useMemo1(() => {
    let children = rawChildren(props)
    let name = rawName(props)
    let value = rawValue(props)
    let disabled = rawDisabled(props)
    let onChange = rawOnChange(props)
    let isInvalid = rawInvalid(props)
    let style = rawStyle(props)
    let kind = rawKind(props)
    let label = rawLabel(props)
    let highlightRow = rawHighlight(props)
    let rest = isNative
      ? JsObject.omitBabelRest(props, excluded)
      : JsObject.omitOwnEnumerable(props, excluded)
    (children, name, value, disabled, onChange, isInvalid, style, kind, label, highlightRow, rest)
  }, [props])
  let value = value->Option.getOr(false)
  let itemDisabled = itemDisabled->Option.getOr(false)
  let kind = kind->Option.getOr(#checkbox)
  let theme = RescriptUi.useTheme()
  let group = ToggleGroup.useGroupContext()
  let selectedValues = groupValues(group)
  let groupKind = groupMode(group)
  let groupDisabled = groupDisabled(group)
  let setFieldValue = groupSetFieldValue(group)
  let maxSelectionsReached = groupLimitReached(group)
  let hover = UseInteractionState.useInteractionState()
  let hovered = interactionState(hover)
  let onHoverIn = interactionEnter(hover)
  let onHoverOut = interactionExit(hover)
  let press = UseInteractionState.useInteractionState()
  let pressed = interactionState(press)
  let onPressIn = interactionEnter(press)
  let onPressOut = interactionExit(press)
  let focus = UseInteractionState.useInteractionState()
  let focused = interactionState(focus)
  let onFocus = interactionEnter(focus)
  let onBlur = interactionExit(focus)
  let haptics = useHaptics()
  let role = groupKind === #radio ? #radio : kind
  let selected = React.useMemo3(() => {
    let included = selectedValues->Array.includes(name)
    JsValue.isTruthy(included) ? included : JsValue.isTruthy(value)
  }, (name, selectedValues, value))
  let disabled = groupDisabled || itemDisabled || (!selected && maxSelectionsReached)
  let onPress = React.useCallback6(() => {
    let next = !selected
    toggleHaptic(haptics, groupKind === #radio || next)->ignore
    setFieldValue({name, value: next})
    switch onChange {
    | Nullable.Value(change) => change(next)->ignore
    | _ => ()
    }
  }, (groupKind, haptics, name, onChange, selected, setFieldValue))
  let disabledValue = Nullable.make(disabled)->Nullable.getOr(false)
  let invalidValue = isInvalid->Nullable.getOr(false)
  let state = React.useMemo7((): state => {
    name,
    selected,
    disabled: disabledValue,
    isInvalid: invalidValue,
    hovered,
    pressed,
    focused,
  }, (focused, hovered, name, pressed, selected, disabledValue, invalidValue))
  let highlightStyle = React.useMemo4(() =>
    if JsValue.isTruthy(highlightRow) {
      Style.Array([
        RescriptUi.roundedFull,
        RescriptUi.pMd,
        hovered ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
        selected
          ? Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)})
          : Style.False,
      ])
    } else {
      Style.Null
    }
  , (highlightRow, hovered, selected, theme))
  let accessibilityState = React.useMemo2(
    () => dict{"disabled": disabledValue, "selected": selected},
    (selected, disabledValue),
  )
  let hostStyle = React.useMemo2(
    () => Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapSm,
      highlightStyle,
      style,
    ]),
    (highlightStyle, style),
  )
  let child = React.useMemo2(
    () => ReactElements.RenderChild.render(children, state),
    (children, state),
  )
  let pressable = React.useMemo1(() => {
    let start = dict{
      "accessibilityHint": JsValue.toUnknown(Nullable.undefined),
      "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop10),
    }
    let finish = dict{
      "disabled": JsValue.toUnknown(disabled),
      "aria-disabled": JsValue.toUnknown(disabledValue),
      "aria-checked": JsValue.toUnknown(selected),
      "aria-invalid": JsValue.toUnknown(isInvalid),
      "aria-label": JsValue.toUnknown(label),
      "role": JsValue.toUnknown(role),
      "accessibilityRole": JsValue.toUnknown(role),
      "accessibilityState": JsValue.toUnknown(accessibilityState),
      "accessibilityLabel": JsValue.toUnknown(label),
      "onPress": JsValue.toUnknown(onPress),
      "onHoverIn": JsValue.toUnknown(onHoverIn),
      "onHoverOut": JsValue.toUnknown(onHoverOut),
      "onPressIn": JsValue.toUnknown(onPressIn),
      "onPressOut": JsValue.toUnknown(onPressOut),
      "onFocus": JsValue.toUnknown(onFocus),
      "onBlur": JsValue.toUnknown(onBlur),
      "style": JsValue.toUnknown(hostStyle),
      "children": JsValue.toUnknown(child),
    }
    let hostProps = if isNative {
      JsObject.assignTwo(start, rest, finish)
    } else {
      JsObject.copyOwnEnumerableTo(start, rest)
      JsObject.copyOwnEnumerableTo(start, finish)
      start
    }
    React.jsx(NativePressable.raw, hostProps)
  }, [
    JsValue.toUnknown(disabled),
    JsValue.toUnknown(isInvalid),
    JsValue.toUnknown(label),
    JsValue.toUnknown(onBlur),
    JsValue.toUnknown(onFocus),
    JsValue.toUnknown(onHoverIn),
    JsValue.toUnknown(onHoverOut),
    JsValue.toUnknown(onPress),
    JsValue.toUnknown(onPressIn),
    JsValue.toUnknown(onPressOut),
    JsValue.toUnknown(rest),
    JsValue.toUnknown(role),
    JsValue.toUnknown(selected),
    JsValue.toUnknown(disabledValue),
    JsValue.toUnknown(accessibilityState),
    JsValue.toUnknown(hostStyle),
    JsValue.toUnknown(child),
  ])
  React.useMemo2(
    () => React.jsx(itemContext->React.Context.provider, {value: state, children: pressable}),
    (state, pressable),
  )
})

let make = \"Item"

// Constructors for existing raw JSX prop orders; renamed `type` must stay before
// other properties when a TypeScript caller's shape is preserved.
@obj
external styledProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~style: NativeStyle.t,
  ~children: ReactElements.RenderChild.t<state>,
) => props = ""

@obj
external hitSlopProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~hitSlop: NativeEvents.hitSlopInput,
  ~children: ReactElements.RenderChild.t<state>,
) => props = ""

@obj
external valueProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~value: bool,
  ~onChange: bool => 'result,
  ~children: ReactElements.RenderChild.t<state>,
) => props = ""
