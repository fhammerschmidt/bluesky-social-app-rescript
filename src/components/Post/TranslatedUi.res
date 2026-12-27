module Style = NativeStyle

@module("#/state/preferences/PreferenceProviders")
external useLanguagePrefs: unit => LanguagePickerUi.prefs = "useLanguagePrefs"

@module("#/locale/helpers")
external isPostInLanguage: (RescriptAtproto.PostView.t, array<string>) => bool = "isPostInLanguage"

@module("#/locale/helpers")
external getPostLanguageTags: RescriptAtproto.PostView.t => array<string> = "getPostLanguageTags"

@module("#/env") external isWeb: bool = "IS_WEB"

module Loader = {
  type props = {size: [#xs], fill: string}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module DismissButton = {
  type props = {
    label: string,
    hitSlop: NativeEvents.hitSlop,
    hoverStyle: Style.t,
    style: Style.t,
    onPress: unit => unknown,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type triggerChild = {props: dict<unknown>}

module SelectTrigger = {
  type props = {label: string, children: triggerChild => React.element}
  @module("#/components/Select") external make: React.component<props> = "Trigger"
}

type overrideMetric = {
  os: string,
  possibleSourceLanguages: Nullable.t<array<string>>,
  expectedSourceLanguage: string,
  expectedTargetLanguage: string,
  resultSourceLanguage: string,
}

@send
external overrideMetric: (PostUi.analytics, [#"translate:override"], overrideMetric) => unknown =
  "metric"

@get external recordText: PostPresentationUi.postRecord => string = "text"
