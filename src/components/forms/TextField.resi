type context = {
  inputRef: Null.t<React.ref<Nullable.t<NativeTextInput.target>>>,
  isInvalid: bool,
  hovered: bool,
  onHoverIn: unit => unit,
  onHoverOut: unit => unit,
  focused: bool,
  onFocus: unit => unit,
  onBlur: unit => unit,
}

let useTextFieldContext: unit => context
type rootProps = {children?: React.element, isInvalid?: bool, style?: NativeStyle.t}
type iconProps = {icon: TEMPLATE.icon}
type labelProps = {nativeID?: string, children?: React.element}

type suffixProps = {
  children?: React.element,
  label: string,
  accessibilityHint?: string,
  style?: NativeStyle.t,
}

type ghostProps = {children: string, value: string}
let \"Root": React.component<rootProps>
let \"Icon": React.component<iconProps>
let \"LabelText": React.component<labelProps>
let \"SuffixText": React.component<suffixProps>
let \"GhostText": React.component<ghostProps>

type sharedInputStyles = {
  chromeHover: NativeStyle.t,
  chromeFocus: NativeStyle.t,
  chromeError: NativeStyle.t,
  chromeErrorHover: NativeStyle.t,
}

let useSharedInputStyles: unit => sharedInputStyles
let createInput: React.component<dict<unknown>> => React.component<dict<unknown>>
let \"Input": React.component<dict<unknown>>
