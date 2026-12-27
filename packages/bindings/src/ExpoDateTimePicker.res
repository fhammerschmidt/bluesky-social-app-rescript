type event
type mode = [#date | #time | #datetime]
type themeVariant = [#light | #dark]

module Spinner = {
  type props = {
    testID: string,
    style: NativeStyle.t,
    value: Date.t,
    onValueChange: (event, Date.t) => unit,
    mode: [#datetime],
    display: [#spinner],
    minimumDate: Date.t,
    themeVariant: themeVariant,
    locale: string,
  }

  @module("@expo/ui/community/datetime-picker")
  external make: React.component<props> = "DateTimePicker"
}

module Dialog = {
  type props = {
    value: Date.t,
    mode: [#date | #time],
    is24Hour: option<bool>,
    minimumDate: Date.t,
    themeVariant: themeVariant,
    onValueChange: (event, Date.t) => unit,
    onDismiss: unit => unit,
  }

  @module("@expo/ui/community/datetime-picker")
  external make: React.component<props> = "DateTimePicker"
}

module DateSpinner = {
  type props = {
    style: NativeStyle.t,
    value: Date.t,
    onValueChange: (event, option<Date.t>) => unit,
    mode: [#date],
    display: [#spinner],
    timeZoneName: [#UTC],
    themeVariant: themeVariant,
    locale: string,
    testID: string,
    maximumDate?: Date.t,
    minimumDate?: Date.t,
  }

  @module("@expo/ui/community/datetime-picker")
  external make: React.component<props> = "DateTimePicker"
}
