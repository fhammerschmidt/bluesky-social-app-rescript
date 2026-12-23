module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

type language = {code3: string, code2: string, name: string}
type prefs = {primaryLanguage: string, appLanguage: string, postLanguageHistory: array<string>}

@module("#/state/preferences/languages")
external useLanguagePrefs: unit => prefs = "useLanguagePrefs"

@module("#/state/preferences/languages")
external fromPostLanguages: array<string> => string = "fromPostLanguages"

@module("#/locale/helpers") external languageName: (language, string) => string = "languageName"

@module("#/locale/helpers")
external codeToLanguageName: (string, string) => string = "codeToLanguageName"

@module("#/locale/languages") external languages: array<language> = "LANGUAGES"
@module("#/locale/languages") external mapCode2: dict<language> = "LANGUAGES_MAP_CODE2"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/alf") @scope("atoms") external pt2xl: Style.t = "pt_2xl"
@module("#/alf") @scope("atoms") external justifyBetween: Style.t = "justify_between"
@module("#/alf") @scope("atoms") external textLeft: Style.t = "text_left"
@module("#/alf") @scope("atoms") external textXl: Style.t = "text_xl"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"
@module("#/alf") @scope("atoms") external mbLg: Style.t = "mb_lg"
@module("#/alf") @scope("atoms") external alignStretch: Style.t = "align_stretch"
@module("#/alf") @scope("atoms") external pb0: Style.t = "pb_0"
@module("#/alf") @scope("atoms") external contents: Style.t = "contents"
@module("#/alf") @scope("atoms") external gap0: Style.t = "gap_0"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external px0: Style.t = "px_0"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@module("#/alf") @scope("atoms") external pt3xl: Style.t = "pt_3xl"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"
@module("#/alf") @scope("atoms") external rounded0: Style.t = "rounded_0"
@module("#/alf") @scope(("tokens", "space")) external xlSpace: float = "xl"
@get external textContrastLow: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@module("react") external useFloatState: float => (float, float => unit) = "useState"
@module("react") external useStringState: string => (string, string => unit) = "useState"

@module("react")
external useArrayState: array<string> => (array<string>, array<string> => unit) = "useState"

@get external openControl: BadgeUi.dialogControl => unit => unit = "open"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@val external stringify: unknown => string = "String"

type layout = {height: float}
type event = {nativeEvent: {"layout": layout}}

module View = {
  type props = {style?: Style.t, onLayout?: event => unit, children?: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module Text = {
  type props = {
    nativeID?: string,
    style: Style.t,
    children: React.element,
    maxFontSizeMultiplier?: float,
    numberOfLines?: float,
  }

  @module("#/components/Typography") external make: React.component<props> = "Text"
}

module Button = {
  type props = {
    variant?: [#ghost],
    size: [#small | #large],
    color: [#primary | #secondary],
    shape?: [#round],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module DialogOuter = {
  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: {"fullHeight": bool},
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

@module("#/components/Dialog") external handle: React.component<dict<unknown>> = "Handle"
@module("#/components/Dialog") external close: React.component<dict<unknown>> = "Close"

module ScrollableInner = {
  type props = {style: Style.t, label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module ErrorBoundary = {
  type props = {renderError: unknown => React.element, children: React.element}
  @module("#/view/com/util/ErrorBoundary") external make: React.component<props> = "ErrorBoundary"
}

module ErrorScreen = {
  type props = {title: string, message: string, details: option<string>}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

module SearchInput = {
  type props = {
    value: string,
    onChangeText: string => unit,
    placeholder: string,
    label: string,
    maxLength: float,
    onClearText: unit => unit,
  }

  @module("#/components/forms/SearchInput") external make: React.component<props> = "SearchInput"
}

@tag("type")
type row = | @as("header") Header({label: string}) | @as("item") Item({lang: language})

type insets = {top: float, bottom: float}

module FlatList = {
  type itemProps = {item: row, index: int}

  type props = {
    data: array<row>,
    @as("ListHeaderComponent") listHeader: React.element,
    stickyHeaderIndices: array<int>,
    contentContainerStyle: Style.t,
    style: Style.t,
    scrollIndicatorInsets: insets,
    renderItem: itemProps => React.element,
    footer: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

module FlatListFooter = {
  type props = {onLayout: event => unit, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "FlatListFooter"
}

module ToggleGroup = {
  type props = {
    values: array<string>,
    onChange: array<string> => unit,
    @as("type") kind: [#checkbox],
    maxSelections: option<float>,
    label: string,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module ToggleItem = {
  type props = {name: string, label: string, style: Style.t, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module ToggleLabel = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "LabelText"
}

@module("#/components/forms/Toggle") external checkbox: React.component<dict<unknown>> = "Checkbox"
@val @scope("Object") external objectValues: dict<'a> => array<'a> = "values"
@module("#/lib/constants") external languageDropdownHitSlop: unknown = "LANG_DROPDOWN_HITSLOP"
@module("#/alf") @scope("atoms") external mrXs: Style.t = "mr_xs"
@module("#/components/Button") external rawButton: React.component<dict<unknown>> = "Button"
@get external currentLanguages: dict<unknown> => Nullable.t<array<string>> = "currentLanguages"
@get external nudgeAt: dict<unknown> => option<float> = "nudgeAt"
@get external onPress: dict<unknown> => Nullable.t<Ui.gestureEvent => unit> = "onPress"
@send external callOnPress: (dict<unknown>, Ui.gestureEvent) => unit = "onPress"

@module("react-native-reanimated") @scope("Easing")
external quad: Bindings.Reanimated.easing = "quad"

@module("react-native-reanimated") @scope("Easing")
external inOut: Bindings.Reanimated.easing => Bindings.Reanimated.easing = "inOut"

@module("react-native-reanimated")
external withSequence4: (float, float, float, float) => float = "withSequence"

@set external setValue: (Bindings.Reanimated.sharedValue<float>, float) => unit = "value"

module Menu = {
  type children = {children: React.element}

  module Root = {
    @module("#/components/Menu") external make: React.component<children> = "Root"
  }

  type trigger = {props: dict<unknown>}

  module Trigger = {
    type props = {label: string, children: trigger => React.element}
    @module("#/components/Menu") external make: React.component<props> = "Trigger"
  }

  module Outer = {
    @module("#/components/Menu") external make: React.component<children> = "Outer"
  }

  module Group = {
    @module("#/components/Menu") external make: React.component<children> = "Group"
  }

  @module("#/components/Menu") external divider: React.component<dict<unknown>> = "Divider"

  module Item = {
    type props = {label: string, onPress: unit => unit, children: React.element}
    @module("#/components/Menu") external make: React.component<props> = "Item"
  }

  module ItemText = {
    @module("#/components/Menu") external make: React.component<children> = "ItemText"
  }

  module ItemRadio = {
    type props = {selected: bool}
    @module("#/components/Menu") external make: React.component<props> = "ItemRadio"
  }

  module ItemIcon = {
    type props = {icon: TEMPLATE.icon}
    @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
  }
}
