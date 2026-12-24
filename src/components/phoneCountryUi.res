module Country = InternationalTelephoneCodes
module Style = Bindings.NativeStyle

@module("#/locale/helpers") external regionName: (string, string) => string = "regionName"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/alf") @scope("atoms") external rounded2xs: Style.t = "rounded_2xs"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"

type item = {
  value: Country.countryCode,
  name: string,
  code: string,
  label: string,
  unicodeFlag: string,
  svgFlag: Bindings.ExpoImage.asset,
}

module Root = {
  type props = {
    value: option<Country.countryCode>,
    onValueChange: Country.countryCode => unit,
    children: React.element,
  }

  @module("#/components/Select") external make: React.component<props> = "Root"
}

module ValueText = {
  type props = {
    placeholder: string,
    webOverrideValue: option<item>,
    children: item => React.element,
  }

  @module("#/components/Select") external make: React.component<props> = "ValueText"
}

module Content = {
  type props = {label: string, items: array<item>, renderItem: item => React.element}
  @module("#/components/Select") external make: React.component<props> = "Content"
}

module Item = {
  type props = {value: Country.countryCode, label: string, children: React.element}
  @module("#/components/Select") external make: React.component<props> = "Item"
}

module ItemText = {
  type props = {style: Style.t, emoji?: bool, children: React.element}
  @module("#/components/Select") external make: React.component<props> = "ItemText"
}

module Separator = {
  @module("#/components/Select")
  external make: React.component<SettingsScreenUi.emptyProps> = "Separator"
}
