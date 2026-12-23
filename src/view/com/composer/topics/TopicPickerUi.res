module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Icon = TEMPLATE

@module("#/alf") @scope("atoms") external bgTransparent: Style.t = "bg_transparent"
@module("#/alf") @scope("atoms") external px0: Style.t = "px_0"
@module("#/alf") @scope("atoms") external pt0: Style.t = "pt_0"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external ptLg: Style.t = "pt_lg"
@module("#/alf") @scope("atoms") external pbSm: Style.t = "pb_sm"
@module("#/alf") @scope("atoms") external plMd: Style.t = "pl_md"
@module("#/alf") @scope("atoms") external pyXs: Style.t = "py_xs"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"
@get external contrast500: Ui.palette => string = "contrast_500"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@get external textContrastLow: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"
@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/lib/hooks/useDebouncedValue")
external useDebouncedValue: (string, float) => string = "useDebouncedValue"

type topicInput = {value: string}

@module("#/lexicons") @scope(("app", "bsky", "feed", "post", "topic"))
external matches: topicInput => bool = "matches"

@module("#/view/com/util/numeric/format")
external formatCount: (Bindings.Lingui.i18n, float) => string = "formatCount"

module HeaderButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    disabled: bool,
    variant: [#ghost],
    color: [#secondary],
    size: [#tiny],
    style: Style.t,
    hoverStyle: Style.t,
    onPress: unit => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Button = {
  type props = {
    testID?: string,
    label: string,
    color: [#secondary],
    size: [#small],
    style?: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {numberOfLines?: float, style?: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module DialogOuter = {
  type props = {
    control: BadgeUi.dialogControl,
    testID: string,
    nativeOptions: {"fullHeight": bool},
    onOpen: unit => unit,
    onClose: unit => unit,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module ScrollableInner = {
  type props = {
    label: string,
    contentContainerStyle: Style.t,
    header: React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

@module("#/components/Dialog") external handle: React.component<dict<unknown>> = "Handle"
@module("#/components/Dialog") external close: React.component<dict<unknown>> = "Close"

module Input = {
  type props = {
    testID: string,
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    autoFocus: bool,
    autoCapitalize: [#none],
    autoCorrect: bool,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module FieldRoot = {
  type props = {isInvalid: bool, style: Style.t, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module FieldIcon = {
  type props = {icon: Icon.icon}
  @module("#/components/forms/TextField") external make: React.component<props> = "Icon"
}

module H2 = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "H2"
}

module Text = {
  type props = {style?: Style.t, accessibilityLiveRegion?: [#polite], children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

module Spinner = {
  type props = {accessibilityLabel: string, accessibilityHint: option<string>, style: Style.t}
  @module("react-native") external make: React.component<props> = "ActivityIndicator"
}

module Pressable = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: option<string>,
    style: Ui.interaction => Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Pressable") external make: React.component<props> = "Pressable"
}

@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"

@module("#/state/queries/search-topics")
external useSearchQuery: (string, bool) => RecentTopics.query = "useSearchTopicsQuery"

@module("react") external useStringState: string => (string, string => unit) = "useState"
