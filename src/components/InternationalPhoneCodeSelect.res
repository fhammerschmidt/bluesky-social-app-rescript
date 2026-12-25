module Style = Bindings.NativeStyle
module Country = InternationalTelephoneCodes
module Lingui = Bindings.Lingui

module Flag = {
  type props = {unicodeFlag: string, svgFlag: Bindings.ExpoImage.asset}

  let make = React.component(({unicodeFlag, svgFlag}: props) =>
    if PhoneCountryUi.isWeb {
      <Bindings.ExpoImage.IconImage
        source=svgFlag
        style={Style.Array([
          PhoneCountryUi.rounded2xs,
          Style.Object(
            dict{
              "height": Bindings.JsValue.toUnknown(13.),
              "aspectRatio": Bindings.JsValue.toUnknown(4. /. 3.),
              "marginRight": Bindings.JsValue.toUnknown(6.),
            },
          ),
          RescriptUi.web(Style.Object(dict{"verticalAlign": Bindings.JsValue.toUnknown("bottom")})),
        ])}
        accessibilityIgnoresInvertColors=true
      />
    } else {
      <Bindings.NativeControls.StyledText
        style={Style.Array([Style.Object(dict{"lineHeight": Bindings.JsValue.toUnknown(21.)})])}
      >
        {React.string(unicodeFlag ++ " ")}
      </Bindings.NativeControls.StyledText>
    }
  )
}

type props = {value: option<Country.countryCode>, onChange: Country.countryCode => unit}

let \"InternationalPhoneCodeSelect" = React.component(({value, onChange}: props) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let location = CountryAllowlist.useGeolocation()
  let defaultCountry = React.useMemo1(
    () => Country.getDefaultCountry(Nullable.make(location)),
    [location],
  )
  let locale = Lingui.locale(i18n)
  let items = React.useMemo2(() => {
    let items = Country.entries()->Array.map(
      ((value, {code, unicodeFlag, svgFlag})) => {
        let name = PhoneCountryUi.regionName(value :> string, locale)
        {PhoneCountryUi.value, name, code, label: name ++ " " ++ code, unicodeFlag, svgFlag}
      },
    )
    items->Array.sort(
      (a, b) =>
        if a.value == defaultCountry {
          -1.
        } else if b.value == defaultCountry {
          1.
        } else {
          a.name->String.localeCompare(b.name)
        },
    )
    items
  }, (locale, defaultCountry))
  let selected = React.useMemo2(
    () => items->Array.find(item => Some(item.value) === value),
    (value, items),
  )
  <PhoneCountryUi.Root value onValueChange=onChange>
    <SettingsScreenUi.Select.Trigger label={l(Lingui.msgTag`Select telephone code`)}>
      <PhoneCountryUi.ValueText placeholder="+..." webOverrideValue=selected>
        {selected => <>
          <Flag unicodeFlag=selected.unicodeFlag svgFlag=selected.svgFlag />
          {React.string(selected.code)}
        </>}
      </PhoneCountryUi.ValueText>
      <SettingsScreenUi.Select.Icon />
    </SettingsScreenUi.Select.Trigger>
    <PhoneCountryUi.Content
      label={l(Lingui.msgTag`Country code`)}
      items
      renderItem={item =>
        <React.Fragment key={item.value :> string}>
          <PhoneCountryUi.Item value=item.value label=item.label>
            <SettingsScreenUi.Select.ItemIndicator />
            <PhoneCountryUi.ItemText style={Style.Array([RescriptUi.flex1])} emoji=true>
              {PhoneCountryUi.isWeb
                ? <Flag unicodeFlag=item.unicodeFlag svgFlag=item.svgFlag />
                : React.string(item.unicodeFlag ++ " ")}
              {React.string(item.name)}
            </PhoneCountryUi.ItemText>
            <PhoneCountryUi.ItemText style={Style.Array([PhoneCountryUi.textRight])}>
              {React.string(" ")}
              {React.string(item.code)}
            </PhoneCountryUi.ItemText>
          </PhoneCountryUi.Item>
          {item.value == defaultCountry ? <PhoneCountryUi.Separator /> : React.null}
        </React.Fragment>}
    />
  </PhoneCountryUi.Root>
})

let make = \"InternationalPhoneCodeSelect"
