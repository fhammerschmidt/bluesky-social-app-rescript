module U = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

type file = {name: string, @as("type") mimeType: string}
type track = {lang: string, file: file}
type pickerProps = {onSelectFile: file => unit, disabled?: bool}

type dialogProps = {
  defaultAltText: string,
  captions: array<track>,
  saveAltText: string => unit,
  setCaptions: (array<track> => array<track>) => unit,
}

type language = {code2: string, code3: string, name: string}
@module("#/locale/languages") external languages: array<language> = "LANGUAGES"
let langCode = lang => V.isTruthy(lang.code2) ? lang.code2 : lang.code3
@module("react-native") @scope("Keyboard") external keyboardIsVisible: unit => bool = "isVisible"
@module("react-native") @scope("Keyboard") external keyboardDismiss: unit => unit = "dismiss"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

type countOptions = {text: string, maxCount: float}

@module("#/lib/strings/helpers")
external isOverMaxGraphemeCount: countOptions => bool = "isOverMaxGraphemeCount"

@module("#/lib/constants") external maxAltTextValue: float = "MAX_ALT_TEXT"
type pluralOptions = {other: string}

@module("@lingui/core/macro")
external pluralOther: (float, pluralOptions) => string = "plural"

@module("#/alf") @scope("atoms") external gapMd: Style.t = "gap_md"
@module("#/alf") @scope("atoms") external gapLg: Style.t = "gap_lg"
@module("#/alf") @scope("atoms") external myXs: Style.t = "my_xs"
@module("#/alf") @scope("atoms") external myMd: Style.t = "my_md"
@module("#/alf") @scope("atoms") external textXl: Style.t = "text_xl"
@module("#/alf") @scope("atoms") external textMd: Style.t = "text_md"
@module("#/alf") @scope("atoms") external mtMd: Style.t = "mt_md"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external mb2xs: Style.t = "mb_2xs"
@module("#/alf") @scope("atoms") external mlSm: Style.t = "ml_sm"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external wFull: Style.t = "w_full"
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external roundedMd: Style.t = "rounded_md"
@module("#/alf") @scope("atoms") external justifyEnd: Style.t = "justify_end"
@get external borderContrastMedium: U.themeAtoms => Style.t = "border_contrast_medium"

module Button = {
  type props = {
    label: string,
    accessibilityHint?: string,
    size: [#tiny | #small | #large],
    color: [#primary | #secondary],
    variant: [#ghost | #outline | #solid],
    shape?: [#round],
    onPress: unit => unit,
    style?: Style.t,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module TextRoot = {
  type props = {isInvalid: bool, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module DialogInput = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    maxLength: float,
    multiline: bool,
    style: Style.t,
    numberOfLines: float,
    onKeyPress: AltTextUi.keyEvent => unit,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

let titleStyle = Style.Array([textXl, U.fontSemiBold, U.leadingTight])
let selectStyle = ReactDOM.Style.unsafeAddStyle({}, {"maxWidth": 200, "flex": 1})
type languagePrefs = {primaryLanguage: string}
@module("#/state/preferences") external useLanguagePrefs: unit => languagePrefs = "useLanguagePrefs"
