module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Input = Bindings.NativeTextInput
module Ui = RescriptUi

type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

type zoom = {enabled: bool}

@module("#/lib/hooks/useViewportZoomLock")
external useViewportZoomLock: zoom => unit = "useViewportZoomLock"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

@module("#/state/events")
external listenSoftReset: (unit => unit) => unit => unit = "listenSoftReset"

type autocompleteOptions = {@as("type") kind: [#profile], query: string}
type autocomplete = {items: array<AutocompleteItemTypes.t>, isFetching: bool}

@module("#/components/Autocomplete")
external useAutocomplete: autocompleteOptions => autocomplete = "useAutocomplete"

type toastOptions = {@as("type") kind: [#success | #error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"
@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/alf")
external nativeAnimation: Bindings.Reanimated.builder => option<Bindings.Reanimated.builder> =
  "native"

@module("#/alf") @scope(("tokens", "space")) external xsSpace: float = "xs"
@module("#/alf") @scope("atoms") external hidden: Style.t = "hidden"
@module("#/alf") @scope("atoms") external pbSm: Style.t = "pb_sm"

module Screen = {
  type props = {testID: string, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Screen"
}

module Center = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Center"
}

module HeaderOuter = ConvoHeaderUi.Outer
module BackButton = ConvoHeaderUi.BackButton
module Slot = ConvoHeaderUi.Slot

module MenuButton = {
  @module("#/components/Layout") @scope("Header")
  external make: React.component<dict<unknown>> = "MenuButton"
}

module HeaderContent = {
  type props = {align: [#left], children: React.element}
  @module("#/components/Layout") @scope("Header") external make: React.component<props> = "Content"
}

module TitleText = {
  type props = {children: React.element}

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "TitleText"
}

module ShareButton = {
  type props = {
    accessibilityRole: [#button],
    size: [#small],
    color: [#secondary],
    shape: [#round],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CancelButton = {
  type props = {
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    onPress: unit => unit,
    hitSlop: Ui.hitSlop,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module DetectedLanguages = {
  type props = {
    query: string,
    filters: SearchParams.filters,
    sort: [#top | #latest],
    enabled: bool,
    onPressLanguage: string => unit,
  }

  @module("#/screens/Search/components/DetectedLanguagesAdmonition")
  external make: React.component<props> = "DetectedLanguagesAdmonition"
}

module SearchInput = {
  type props = {
    testID: string,
    ref: React.ref<Nullable.t<Input.target>>,
    value: string,
    onFocus: unit => unit,
    onChangeText: string => unit,
    onClearText: unit => unit,
    onSubmitEditing: unit => unit,
    placeholder: string,
    hitSlop: Ui.hitSlop,
    hotkey: bool,
    fixedParams: bool,
    onSelectProfile: (Profile.view, int) => unit,
    onSelectSearch: string => unit,
  }

  @module("#/screens/Search/components/SearchAutocompleteInput")
  external make: React.component<props> = "SearchAutocompleteInput"
}

@get external tab: dict<unknown> => option<SearchQueryManager.tab> = "tab"
@set external setLang: (SearchParams.filters, option<string>) => unit = "lang"
