module U = LanguagePickerUi
module Ui = RescriptUi
module Menu = U.Menu
module Lingui = Bindings.Lingui
module Style = NativeStyle
module JsValue = Bindings.JsValue
module Dropdown = AdvancedSearchDropdown

type props = {showIcon: option<bool>, value: string, onChange: string => unit}
type row = {label: string, value: string, key: string}

let sortedLanguages = (~appLanguage, ~contentLanguages, ~primaryLanguage) => {
  let languages = Languages.languages
  let rows =
    languages
    ->Array.filterWithIndex((lang, index) =>
      lang.Languages.code2 !== "" &&
        index === languages->Array.findIndex(t => t.Languages.code2 === lang.code2)
    )
    ->Array.map(lang => {
      label: LocaleHelpers.languageName(lang, appLanguage),
      value: lang.code2,
      key: lang.code2 ++ lang.code3,
    })
  // Skip "ast", whose three-letter code overlaps "as".
  let common = value =>
    Languages.appLanguages->Array.some(lang =>
      lang.code2 !== #ast && (lang.code2 :> string)->String.startsWith(value)
    )
  rows->Array.sort((a, b) => {
    let aIsUser = contentLanguages->Array.includes(a.value)
    let bIsUser = contentLanguages->Array.includes(b.value)
    if aIsUser && !bIsUser {
      -1.
    } else if bIsUser && !aIsUser {
      1.
    } else {
      let aIsCommon = common(a.value)
      let bIsCommon = common(b.value)
      if aIsCommon && !bIsCommon {
        -1.
      } else if bIsCommon && !aIsCommon {
        1.
      } else {
        a.label->String.localeCompare(b.label, ~locales=[primaryLanguage])
      }
    }
  })
  rows
}

let \"SearchLanguageDropdown" = React.component((props: props) => {
  let {value, onChange} = props
  let showIcon = props.showIcon->Option.getOr(true)
  let {translate: l} = Lingui.useLingui()
  let {appLanguage, contentLanguages, primaryLanguage} = U.useLanguagePrefs()
  let languages = React.useMemo3(
    () => sortedLanguages(~appLanguage, ~contentLanguages, ~primaryLanguage),
    (appLanguage, contentLanguages, primaryLanguage),
  )
  let currentLanguageLabel = switch languages->Array.find(lang => lang.value === value) {
  | Some(lang) => lang.label
  | None => l(Lingui.msg({message: "No language filter"}))
  }

  <Menu.Root>
    <Menu.Trigger
      label={l(
        Lingui.msg({
          message: Lingui.macroTemplate`Filter search by language (currently: ${Lingui.Text(
            currentLanguageLabel,
          )})`,
        }),
      )}
    >
      {trigger =>
        React.jsxs(
          ConvoUi.rawButton,
          dict{
            ...trigger.props,
            "label": trigger.props->ConvoUi.triggerLabel,
            "size": JsValue.toUnknown("small"),
            "color": JsValue.toUnknown("secondary"),
            "variant": JsValue.toUnknown("solid"),
            "style": JsValue.toUnknown(
              showIcon ? Ui.native(Style.Array([Ui.pySm, Ui.pxSm])) : Style.Null,
            ),
            "children": JsValue.toUnknown(
              React.array([
                showIcon
                  ? <Dropdown.ButtonIcon icon={SvgIconGlobe.\"Earth_Stroke2_Corner0_Rounded"} />
                  : React.null,
                <Dropdown.ButtonText>{React.string(currentLanguageLabel)}</Dropdown.ButtonText>,
                Dropdown.chevron(),
              ]),
            ),
          },
        )}
    </Menu.Trigger>
    <Menu.Outer>
      <Menu.Item
        label={l(Lingui.msg({message: "No language filter"}))} onPress={() => onChange("")}
      >
        <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "No language filter"}))}</Menu.ItemText>
        <Menu.ItemRadio selected={value === ""} />
      </Menu.Item>
      {React.jsx(Menu.divider, dict{})}
      <Menu.Group>
        {languages
        ->Array.map(lang =>
          <Menu.Item key={lang.key} label={lang.label} onPress={() => onChange(lang.value)}>
            <Menu.ItemText>{React.string(lang.label)}</Menu.ItemText>
            <Menu.ItemRadio selected={value === lang.value} />
          </Menu.Item>
        )
        ->React.array}
      </Menu.Group>
    </Menu.Outer>
  </Menu.Root>
})
