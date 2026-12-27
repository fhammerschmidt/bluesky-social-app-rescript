type state = AgeAssuranceTypes.state
type statusValues = AgeAssuranceTypes.statusValues
type accessValues = AgeAssuranceTypes.accessValues

type context = {
  state: state,
  flags: AgeAssuranceTypes.flags,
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

type initDialogMetric = {hasInitiatedPreviously: bool}

@send
external metricInitDialogOpen: (PostUi.analytics, string, initDialogMetric) => unknown = "metric"

module InitDialog = {
  type props = {control: BadgeUi.dialogControl}

  @module("#/components/ageAssurance/AgeAssuranceInitDialog")
  external make: React.component<props> = "AgeAssuranceInitDialog"
}

module AppealDialog = {
  type props = {control: BadgeUi.dialogControl}

  @module("#/components/ageAssurance/AgeAssuranceAppealDialog")
  external make: React.component<props> = "AgeAssuranceAppealDialog"
}

module Warning = {
  type props = {@as("type") kind: [#warning], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module VerifyButton = {
  type props = {
    label: string,
    size: [#small | #large],
    color: [#primary | #secondary],
    disabled: bool,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type locationAcquired = {
  geolocation: GeolocationTypes.t,
  setDialogError: string => unit,
  disableDialogAction: unit => unit,
  closeDialog: (unit => unit) => unit,
}

module DeviceLocationRequestDialog = {
  type props = {control: BadgeUi.dialogControl, onLocationAcquired: locationAcquired => unit}

  @module("#/components/dialogs/DeviceLocationRequestDialog")
  external make: React.component<props> = "DeviceLocationRequestDialog"
}

type deviceGeolocationApi = {setDeviceGeolocation: GeolocationTypes.t => unit}

@module("#/geolocation")
external useDeviceGeolocationApi: unit => deviceGeolocationApi = "useDeviceGeolocationApi"

type dateOptions = {dateStyle: [#medium], timeStyle: [#medium]}

@module("#/lib/strings/time")
external formatDateTime: (Lingui.i18n, string, dateOptions) => string = "formatDateTime"
