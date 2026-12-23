module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module NativeInput = Bindings.NativeTextInput
module Sift = Bindings.Sift
module Item = AutocompleteItemTypes

type inputRef = ComposerAutocompleteUi.reactRef<NativeInput.target>

// Keep the public open TextField props, including unrecognized enumerable keys.
// Read only the keys this wrapper actually owns; the rest is forwarded unchanged.
type props = dict<unknown>
@get external fixedParams: props => option<bool> = "fixedParams"

@get @return(nullable)
external onSelectProfile: props => option<(Profile.view, int) => unit> = "onSelectProfile"

@get @return(nullable) external onSelectSearch: props => option<string => unit> = "onSelectSearch"
@get external value: props => option<string> = "value"

@get @return(nullable)
external onFocus: props => option<Bindings.NativeEvents.focusEvent => unit> = "onFocus"

@get @return(nullable)
external onBlur: props => option<Bindings.NativeEvents.focusEvent => unit> = "onBlur"

@get @return(nullable) external onChangeText: props => option<string => unit> = "onChangeText"
@get external inputRef: props => inputRef = "ref"
@get external anchorRef: dict<unknown> => inputRef = "ref"

@module("#/components/forms/SearchInput")
external searchInput: React.component<props> = "SearchInput"

@module("#/lib/merge-refs")
external mergeRefs: array<inputRef> => inputRef = "mergeRefs"

@module("#/components/Autocomplete/useTopicAutocomplete")
external useSearchAutocomplete: string => array<Item.t> = "useSearchAutocomplete"

module Dropdown = {
  type props = {
    sift: Sift.t,
    data: array<Item.t>,
    onSelect: Item.t => unit,
    onDismiss: unit => unit,
    fullWidth: bool,
  }

  @module("#/components/Autocomplete") external make: React.component<props> = "Autocomplete"
}

type navigation
type topic = {value: string}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external navigateTopic: (navigation, [#TopicFeed], topic) => unit = "navigate"

@module("#/alf") @scope("atoms") external pSm: Style.t = "p_sm"
