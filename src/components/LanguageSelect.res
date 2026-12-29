type item = {label: string, value: string}

type props = {
  value?: string,
  onChange: string => unit,
  items?: array<item>,
  label?: string,
  disabledBlueskySupportedLanguageSanitization?: bool,
}

let defaultItems: array<item> = Languages.appLanguages->Array.map((lang): item => {
  label: lang.name,
  value: (lang.code2 :> string),
})

let renderItem = ({label, value}: item, _, _) =>
  <Select.ItemView value label>
    <Select.ItemIndicatorView />
    <Select.ItemTextView>{React.string(label)}</Select.ItemTextView>
  </Select.ItemView>

@react.componentWithProps
let make = (
  {?value, onChange, ?items, ?label, ?disabledBlueskySupportedLanguageSanitization}: props,
) => {
  let {translate: l} = Lingui.useLingui()
  let disabled = disabledBlueskySupportedLanguageSanitization->Option.getOr(false)
  let selectValue = switch value {
  | Some(value) if value !== "" && !disabled =>
    Some(LocaleHelpers.sanitizeAppLanguageSetting(value) :> string)
  | _ => value
  }
  let handleOnChange = value =>
    if value !== "" {
      onChange(disabled ? value : (LocaleHelpers.sanitizeAppLanguageSetting(value) :> string))
    }
  <Select.RootView value=?selectValue onValueChange=handleOnChange>
    <Select.TriggerView
      label={l(Lingui.msgTag`Select language`)}
      children={ReactElements.RenderChild.node(
        <>
          <Select.ValueTextView placeholder={l(Lingui.msgTag`Select language`)} />
          <Select.IconView />
        </>,
      )}
    />
    <Select.ContentView ?label renderItem items={items->Option.getOr(defaultItems)} />
  </Select.RootView>
}

let \"LanguageSelect" = make
