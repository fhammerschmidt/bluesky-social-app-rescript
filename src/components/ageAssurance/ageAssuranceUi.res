type status = [#unknown | #pending | #assured | #blocked]
type access = [#unknown | #none | #safe | #full]
type state = {status: status, access: access, error?: [#config | #"account-data"]}
type statusValues = {@as("Assured") assured: status}
type accessValues = {@as("Full") full: access}

type context = {
  state: state,
  @as("Status") status: statusValues,
  @as("Access") access: accessValues,
}

@module("#/ageAssurance") external useAgeAssurance: unit => context = "useAgeAssurance"

type config
@module("#/ageAssurance/data") external refetchConfig: unit => promise<config> = "refetchConfig"

module Admonition = {
  module Outer = {
    type props = {@as("type") kind: [#error], style: NativeStyle.t, children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Outer"
  }

  module Row = SettingsAccountUi.Admonition.Row
  module Content = SettingsAccountUi.Admonition.Content
  module Text = SettingsAccountUi.Admonition.Text
  module Icon = SettingsAccountUi.Admonition.Icon

  module Button = {
    type props = {
      color: [#negative_subtle],
      label: string,
      onPress: unit => promise<unknown>,
      children: React.element,
    }

    @module("#/components/Admonition") external make: React.component<props> = "Button"
  }

  module Tip = {
    type props = {@as("type") kind: [#tip], children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Admonition"
  }
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, position?: [#right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module AccountLink = {
  type props = {
    label: string,
    to: string,
    size: [#small],
    variant: [#solid],
    color: [#primary],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}
