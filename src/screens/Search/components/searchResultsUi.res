module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi

@module("#/state/queries/unstable-profile-cache")
external cacheProfile: (Bindings.ReactQuery.client, Profile.view) => unit =
  "unstableCacheProfileView"

module ProfileLink = {
  type props = {
    testID: string,
    to: string,
    label: string,
    onPress: unit => unit,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Outer = {
  type props = {children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Outer"
}

module Header = DmProfilePickerUi.Header

module Avatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module NameAndHandle = AdvancedSearchAutocompleteUi.NameAndHandle

type topic = {key: string, value: string}

@module("#/components/Autocomplete/useTopicAutocomplete")
external useTopics: string => array<topic> = "useTopicAutocomplete"

module TopicSuggestion = {
  type props = {topic: topic, children: (string, React.element) => React.element}

  @module("#/components/Autocomplete/AutocompleteItemTopic")
  external make: React.component<props> = "TopicSuggestion"
}

module TopicLink = {
  type props = {
    to: string,
    label: string,
    onPress: unit => unit,
    style: Style.t,
    hoverStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Link = {
  type props = {label: string, to: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Content = {
  type props = {
    keyboardShouldPersistTaps?: [#handled],
    keyboardDismissMode?: [#"on-drag" | #interactive],
    children: React.element,
  }

  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/alf") external nativeAction: (unit => unit) => option<unit => unit> = "native"
@module("#/alf") @scope("atoms") external pyXl: Style.t = "py_xl"
@module("#/alf") @scope("atoms") external pyLg: Style.t = "py_lg"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"
@module("#/alf") @scope("atoms") external ptMd: Style.t = "pt_md"
@module("#/alf") @scope("atoms") external pbLg: Style.t = "pb_lg"
@module("#/alf") @scope("atoms") external flexWrap: Style.t = "flex_wrap"
@get external bgContrast50: Ui.themeAtoms => dict<unknown> = "bg_contrast_50"
@module("#/lib/routes/links") external makeTopicLink: string => string = "makeTopicLink"
