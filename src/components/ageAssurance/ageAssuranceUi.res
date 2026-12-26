type status = [#unknown | #pending | #assured | #blocked]
type access = [#unknown | #none | #safe | #full]

type state = {
  status: status,
  access: access,
  error?: [#config | #"account-data"],
  lastInitiatedAt?: string,
}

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

@module("#/components/ageAssurance/AgeAssuranceInitDialog")
external useDialogControl: unit => BadgeUi.dialogControl = "useDialogControl"

module InlineSettingsLink = {
  type props = {label: string, to: string, style: NativeStyle.t, onPress: unit => unit}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module DismissNoticeButton = {
  type props = {
    label: string,
    size: [#tiny],
    variant: [#solid],
    color: [#secondary_inverted],
    shape: [#round],
    onPress: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DismissBannerButton = {
  type props = {
    label: string,
    size: [#small],
    onPress: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module BannerLink = {
  type props = {
    label: string,
    to: string,
    onPress: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}
