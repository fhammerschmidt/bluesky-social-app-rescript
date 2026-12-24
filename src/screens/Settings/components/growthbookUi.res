// The app's existing GrowthBook singleton and refresh wrapper.
@module("#/analytics/features") external keys: dict<string> = "Features"
type engine
@module("#/analytics/features") external features: engine = "features"
type feature = {value: unknown}
@send external evalFeature: (engine, string) => feature = "evalFeature"
type refreshOptions = {strategy: [#"prefer-fresh-gates"]}
@module("#/analytics/features") external refresh: refreshOptions => promise<unit> = "refresh"
type toastOptions = {@as("type") kind: [#success | #error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

module ScrollableInner = {
  type props = {label: string, header: React.element, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Header = {
  @module("#/components/Dialog")
  external make: React.component<SettingsScreenUi.childrenProps> = "Header"
}

module HeaderText = {
  @module("#/components/Dialog")
  external make: React.component<SettingsScreenUi.childrenProps> = "HeaderText"
}

module RefreshButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    disabled: bool,
    color: [#secondary],
    size: [#small],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#sm]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Avatar = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    moderationOpts: Bindings.ProfileModeration.options,
    disabledPreview: bool,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module Close = {
  @module("#/components/Dialog")
  external make: React.component<SettingsScreenUi.emptyProps> = "Close"
}

module Handle = {
  @module("#/components/Dialog")
  external make: React.component<SettingsScreenUi.emptyProps> = "Handle"
}
