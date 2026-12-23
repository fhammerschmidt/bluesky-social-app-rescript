module Style = Bindings.NativeStyle
module Ui = RescriptUi
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module ButtonIcon = LanguagePickerUi.ButtonIcon

@module("#/alf") @scope("atoms") external pr2xl: Style.t = "pr_2xl"

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#tiny],
    color: [#secondary],
    shape: [#round],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module TextRoot = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module DialogInput = {
  type props = {
    label: string,
    value: string,
    placeholder: option<string>,
    keyboardAppearance: [#light | #dark],
    autoCorrect: bool,
    autoComplete: [#off],
    autoCapitalize: [#none],
    style: Style.t,
    onChangeText: string => unit,
    onSubmitEditing: option<unit => unit>,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module DateField = {
  type props = {
    label: string,
    value: string,
    placeholder: string,
    accessibilityHint: option<string>,
    maximumDate: string,
    minimumDate: option<string>,
    onChangeDate: string => unit,
    onConfirm: string => unit,
  }

  @module("#/components/forms/DateField") external make: React.component<props> = "DateField"
}

let clearButton = (~label, ~onClear, ~right) =>
  <View
    style={Style.Array([
      Ui.absolute,
      Ui.justifyCenter,
      Style.Object(
        dict{
          "top": JsValue.toUnknown(0),
          "bottom": JsValue.toUnknown(0),
          "right": JsValue.toUnknown(right),
        },
      ),
    ])}
  >
    <Button label onPress=onClear size=#tiny color=#secondary shape=#round>
      <ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
    </Button>
  </View>

type textProps = {
  label: string,
  value: string,
  placeholder: option<string>,
  onChangeText: string => unit,
  onSubmitEditing: option<unit => unit>,
}

module FocusInput = {
  type props = {
    label: string,
    value: string,
    placeholder: option<string>,
    keyboardAppearance: [#light | #dark],
    autoCorrect: bool,
    autoComplete: [#off],
    autoCapitalize: [#none],
    style: Style.t,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    onSubmitEditing: option<unit => unit>,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

@module("#/components/Dialog")
external rawInput: React.component<dict<unknown>> = "Input"
