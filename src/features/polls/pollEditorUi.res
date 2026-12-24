module Style = Bindings.NativeStyle

type a11y = {screenReaderEnabled: bool}
@module("#/state/a11y") external useA11y: unit => a11y = "useA11y"
type dateOptions = {dateStyle: [#medium], timeStyle: [#short]}

@module("#/lib/strings/time")
external formatDateTime: (Bindings.Lingui.i18n, string, dateOptions) => string = "formatDateTime"

module SortableList = {
  type props = {
    data: array<PollState.pollOptionDraft>,
    keyExtractor: PollState.pollOptionDraft => string,
    itemHeight: float,
    onReorder: array<PollState.pollOptionDraft> => unit,
    renderItem: (PollState.pollOptionDraft, React.element) => React.element,
  }

  @module("#/components/DraggableList") external make: React.component<props> = "SortableList"
}

module DurationButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    size: [#tiny],
    variant: [#ghost],
    color: [#secondary],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module RoundButton = {
  type props = {
    testID: string,
    label: string,
    size: [#small],
    color: [#secondary],
    shape: [#round],
    variant?: [#ghost],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module AddButton = {
  type props = {
    testID: string,
    label: string,
    size: [#small],
    color: [#primary_subtle],
    disabled: bool,
    style: Style.t,
    hoverStyle: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#xs]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module FieldRoot = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module FieldInput = {
  type props = {
    testID: string,
    label: string,
    placeholder: string,
    value: string,
    style: Style.t,
    autoFocus: bool,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    onKeyPress: option<AltTextUi.keyEvent => unit>,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module SuffixText = {
  type props = {label: string, style: Style.t, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "SuffixText"
}
