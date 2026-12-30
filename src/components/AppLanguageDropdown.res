module Style = NativeStyle
module Ui = RescriptUi

type props = {}
// The Select trigger forwards open native or Radix host props (including ref,
// callbacks and ARIA fields). Retain those at the actual Button ABI.
// Only use these host projections in the JSX spread below; all required
// app-owned Button props, including label and children, are supplied there.
external nativeHostProps: SelectTypes.nativeHost => Button.nodeProps = "%identity"
external webHostProps: SelectTypes.webHost => Button.nodeProps = "%identity"

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let queryClient = ReactQuery.useQueryClient()
  let langPrefs = PreferenceProviders.useLanguagePrefs()
  let setLangPrefs = PreferenceProviders.useLanguagePrefsApi()
  let sanitizedLang = (LocaleHelpers.sanitizeAppLanguageSetting(langPrefs.appLanguage) :> string)
  let onChangeAppLanguage = React.useCallback3(value => {
    if value !== "" {
      if sanitizedLang !== value {
        setLangPrefs.setAppLanguage(LocaleHelpers.sanitizeAppLanguageSetting(value) :> string)
      }
      LegacyPostFeedQuery.resetPostsFeedQueries(queryClient, None)
    }
  }, (sanitizedLang, setLangPrefs, queryClient))
  <Select.RootView value=sanitizedLang onValueChange=onChangeAppLanguage>
    <Select.TriggerView
      label={l(Lingui.msgTag`Change app language`)}
      children={ReactElements.RenderChild.renderer(trigger => {
        let (props, label) = switch trigger {
        | SelectTypes.Native({props}) => (nativeHostProps(props), props.accessibilityLabel)
        | Web({props}) => (webHostProps(props), props.accessibilityLabel)
        }
        let color = Style.Array([Style.Object(theme.atoms.text_contrast_medium)])
        <Button
          {...props}
          label
          size={AppEnv.isWeb ? #tiny : #small}
          variant=#ghost
          color=#secondary
          shape=#rectangular
          style={Style.Array([
            Ui.prXs,
            Ui.plSm,
            Style.Array(
              AppEnv.isWeb
                ? [Style.Object(dict{"alignSelf": JsValue.toUnknown("flex-start")}), Ui.gapSm]
                : [Ui.gapXs],
            ),
          ])}
        >
          <Button.Icon icon={SvgIconGlobe.\"Earth_Stroke2_Corner2_Rounded"} size=#md />
          <Select.ValueTextView
            placeholder={l(Lingui.msgTag`Select an app language`)} style=color
          />
          <Select.IconView style=color />
        </Button>
      })}
    />
    <Select.ContentView
      label={l(Lingui.msgTag`Select language`)}
      renderItem={({label, value}: LanguageSelect.item, _, _) =>
        <Select.ItemView value label style=?{Style.optionalProp(Ui.web(Style.Array([Ui.pointer])))}>
          <Select.ItemIndicatorView />
          <Select.ItemTextView>{React.string(label)}</Select.ItemTextView>
        </Select.ItemView>}
      items={Languages.appLanguages->Array.map((lang): LanguageSelect.item => {
        label: lang.name,
        value: (lang.code2 :> string),
      })}
    />
  </Select.RootView>
}

let \"AppLanguageDropdown" = make
