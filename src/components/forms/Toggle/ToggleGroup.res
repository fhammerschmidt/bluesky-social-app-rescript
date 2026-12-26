module Style = NativeStyle

type mode = [#radio | #checkbox]
type fieldChange = {name: string, value: bool}
@get external fieldName: fieldChange => string = "name"
@get external fieldValue: fieldChange => bool = "value"

type context = {
  values: array<string>,
  @as("type") kind: mode,
  disabled: Null.t<bool>,
  maxSelectionsReached: bool,
  setFieldValue: fieldChange => unit,
}

@obj
external defaultContext: (
  ~\"type": mode,
  ~values: array<string>,
  ~disabled: Null.t<bool>,
  ~maxSelectionsReached: bool,
  ~setFieldValue: fieldChange => unit,
) => context = ""

let groupContext = React.createContext(
  defaultContext(
    ~\"type"=#checkbox,
    ~values=[],
    ~disabled=Null.make(false),
    ~maxSelectionsReached=false,
    ~setFieldValue=_ => (),
  ),
)

ReactState.setContextDisplayName(groupContext, "ToggleGroupContext")
let useGroupContext = () => React.useContext(groupContext)

type props = {
  label: string,
  @as("type") kind?: mode,
  maxSelections?: float,
  disabled?: Null.t<bool>,
  values: array<string>,
  onChange: array<string> => unit,
  style?: Style.t,
  children: React.element,
}

@get external rawChildren: props => React.element = "children"
@get external rawValues: props => array<string> = "values"
@get external rawOnChange: props => array<string> => unknown = "onChange"
@get external rawDisabled: props => Nullable.t<bool> = "disabled"
@get external rawKind: props => option<mode> = "type"
@get external rawMax: props => Nullable.t<float> = "maxSelections"
@get external rawLabel: props => string = "label"
@get external rawStyle: props => Style.t = "style"

let \"Group" = React.component(@directive("'use no memo'") (props: props) => {
  let children = rawChildren(props)
  let providedValues = rawValues(props)
  let onChange = rawOnChange(props)
  let disabled = rawDisabled(props)
  let kind = rawKind(props)
  let maxSelections = rawMax(props)
  let label = rawLabel(props)
  let style = rawStyle(props)
  let disabled = switch disabled {
  | Nullable.Undefined => Null.make(false)
  | Null => Null.null
  | Value(value) => Null.make(value)
  }
  let kind = kind->Option.getOr(#checkbox)
  let groupRole = kind === #radio ? Some(#radiogroup) : None
  let values = React.useMemo2(
    () => kind === #radio ? JsArray.slice(providedValues, 0.0, 1.0) : providedValues,
    (providedValues, kind),
  )
  let setFieldValue = React.useCallback3(input => {
    let name = fieldName(input)
    let value = fieldValue(input)
    if kind === #checkbox {
      let pruned = values->JsArray.filter(v => v !== name)
      let next = value ? JsArray.concatValue(pruned, name) : pruned
      onChange(next)->ignore
    } else {
      onChange([name])->ignore
    }
  }, (onChange, kind, values))
  let maxReached =
    kind === #checkbox &&
    JsValue.isTruthy(maxSelections) &&
    JsArray.rawLength(values) >= Nullable.getUnsafe(maxSelections)
  let context = React.useMemo5(
    (): context => {values, kind, disabled, maxSelectionsReached: maxReached, setFieldValue},
    (disabled, maxReached, setFieldValue, kind, values),
  )
  let style = React.useMemo1(() => Style.Array([RescriptUi.wFull, style]), [style])
  let roleDetails = React.useMemo2(() =>
    groupRole === Some(#radiogroup)
      ? dict{
          "aria-label": JsValue.toUnknown(label),
          "accessibilityLabel": JsValue.toUnknown(label),
          "accessibilityRole": JsValue.toUnknown(groupRole),
        }
      : dict{}
  , (groupRole, label))
  let view = React.useMemo4(
    () =>
      React.jsx(
        NativeView.raw,
        JsObject.assignTwo(
          dict{"style": JsValue.toUnknown(style), "role": JsValue.toUnknown(groupRole)},
          roleDetails,
          dict{"children": JsValue.toUnknown(children)},
        ),
      ),
    (children, groupRole, style, roleDetails),
  )
  React.useMemo2(
    () => React.jsx(groupContext->React.Context.provider, {value: context, children: view}),
    (context, view),
  )
})

let make = \"Group"
