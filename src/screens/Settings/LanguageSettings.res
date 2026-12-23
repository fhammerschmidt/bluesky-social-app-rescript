module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Select = SettingsScreenUi.Select
module Toggle = SettingsScreenUi.Toggle

type api = {
  setPrimaryLanguage: string => unit,
  setAppLanguage: string => unit,
  setContentLanguages: array<string> => unit,
}

@module("#/state/preferences")
external useLanguagePrefs: unit => LanguagePickerUi.prefs = "useLanguagePrefs"

@module("#/state/preferences") external useLanguagePrefsApi: unit => api = "useLanguagePrefsApi"

@module("#/locale/helpers")
external sanitizeAppLanguageSetting: string => string = "sanitizeAppLanguageSetting"

let dedupedLanguages =
  LanguagePickerUi.languages->Array.filterWithIndex((lang, i) =>
    Bindings.JsValue.isTruthy(lang.code2) &&
    LanguagePickerUi.languages->Array.findIndex(l => l.code2 == lang.code2) == i
  )

let renderLanguageItem = ({label, value}: Select.item) =>
  <Select.Item value label>
    <Select.ItemIndicator />
    <Select.ItemText>{React.string(label)}</Select.ItemText>
  </Select.Item>

type props = {key?: string}

let \"LanguageSettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let langPrefs = useLanguagePrefs()
  let setLangPrefs = useLanguagePrefsApi()
  let (contentLanguages, setLocalContentLanguages) = Bindings.ReactState.useStringArrayState(
    langPrefs.contentLanguages,
  )
  let setContentLanguages = React.useCallback1(languages => {
    setLocalContentLanguages(languages)
    Bindings.NativeView.requestAnimationFrame(
      () => setLangPrefs.setContentLanguages(languages),
    )->ignore
  }, [setLangPrefs])
  let contentLanguagePrefsControl = BadgeUi.useDialogControl()
  let onChangePrimaryLanguage = React.useCallback2(value => {
    if Bindings.JsValue.isTruthy(value) && langPrefs.primaryLanguage != value {
      setLangPrefs.setPrimaryLanguage(value)
    }
  }, (langPrefs, setLangPrefs))
  let onChangeAppLanguage = React.useCallback2(value => {
    if Bindings.JsValue.isTruthy(value) && langPrefs.appLanguage != value {
      setLangPrefs.setAppLanguage(sanitizeAppLanguageSetting(value))
    }
  }, (langPrefs, setLangPrefs))
  let (recentLanguages, setRecentLanguages) = React.useState(() => langPrefs.contentLanguages)
  let possibleLanguages = React.useMemo3(() =>
    // Preserve the original Set input: spreading a JS string iterates its code points.
    [
      ...recentLanguages,
      ...contentLanguages,
      ...Bindings.JsArray.fromString(langPrefs.primaryLanguage),
    ]
    ->Set.fromArray
    ->Set.toArray
    ->Array.filterMap(lang => LanguagePickerUi.languages->Array.find(l => l.code2 == lang))
  , (recentLanguages, contentLanguages, langPrefs.primaryLanguage))
  <SettingsScreenUi.Screen testID="PreferencesLanguagesScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Languages"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.GroupComponent iconInset=false>
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "App language"}))}
          </SettingsList.ItemTextComponent>
          <Bindings.NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.wFull])}>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug])}>
              {Lingui.trans(
                Lingui.msg({message: "Select which language to use for the app's user interface."}),
              )}
            </RescriptUi.Text>
            <Select.Root
              value={sanitizeAppLanguageSetting(langPrefs.appLanguage)}
              onValueChange=onChangeAppLanguage
            >
              <Select.Trigger label={l(Lingui.msgTag`Select app language`)}>
                <Select.ValueText />
                <Select.Icon />
              </Select.Trigger>
              <Select.Content
                label={l(Lingui.msgTag`App language`)}
                renderItem={item => renderLanguageItem(item)}
                items={LanguagePickerUi.appLanguages->Array.map(lang => {
                  Select.label: lang.name,
                  value: lang.code2,
                })}
              />
            </Select.Root>
          </Bindings.NativeView>
        </SettingsList.GroupComponent>
        <SettingsList.DividerComponent />
        <SettingsList.GroupComponent iconInset=false>
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Primary language"}))}
          </SettingsList.ItemTextComponent>
          <Bindings.NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.wFull])}>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug])}>
              {Lingui.trans(
                Lingui.msg({
                  message: "Select your preferred language for translations in your feed.",
                }),
              )}
            </RescriptUi.Text>
            <Select.Root value=langPrefs.primaryLanguage onValueChange=onChangePrimaryLanguage>
              <Select.Trigger label={l(Lingui.msgTag`Select primary language`)}>
                <Select.ValueText />
                <Select.Icon />
              </Select.Trigger>
              <Select.Content
                label={l(Lingui.msgTag`Primary language`)}
                renderItem={item => renderLanguageItem(item)}
                items={dedupedLanguages
                ->Array.map(lang => {
                  Select.label: LanguagePickerUi.languageName(lang, langPrefs.appLanguage),
                  value: lang.code2,
                })
                ->Bindings.JsArray.sort((a, b) =>
                  a.label->Bindings.JsString.localeCompareWithLocale(b.label, langPrefs.appLanguage)
                )}
              />
            </Select.Root>
          </Bindings.NativeView>
        </SettingsList.GroupComponent>
        <SettingsList.DividerComponent />
        <SettingsList.GroupComponent iconInset=false>
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Content languages"}))}
          </SettingsList.ItemTextComponent>
          <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug])}>
              {Lingui.trans(
                Lingui.msg({
                  message: "Select which languages you want your subscribed feeds to include. If none are selected, all languages will be shown.",
                }),
              )}
            </RescriptUi.Text>
            {contentLanguages->Array.length == 0
              ? <SettingsScreenUi.Info kind=#info>
                  {Lingui.trans(
                    Lingui.msg({message: "All languages will be shown in your feeds."}),
                  )}
                </SettingsScreenUi.Info>
              : React.null}
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400)})),
              ])}
            >
              <Toggle.Group
                label={l(Lingui.msgTag`Select content languages`)}
                values=contentLanguages
                onChange=setContentLanguages
              >
                <Toggle.PanelGroup>
                  {React.array(
                    possibleLanguages->Array.mapWithIndex((language, index) => {
                      let name = LanguagePickerUi.languageName(language, langPrefs.appLanguage)
                      <Toggle.GroupItem key=language.code2 name=language.code2 label=name>
                        {({selected}) =>
                          <Toggle.Panel active=selected adjacent={index == 0 ? #trailing : #both}>
                            <Toggle.Checkbox />
                            <Toggle.PanelText>{React.string(name)}</Toggle.PanelText>
                          </Toggle.Panel>}
                      </Toggle.GroupItem>
                    }),
                  )}
                  <SettingsScreenUi.Button
                    label={l(Lingui.msgTag`Add more languages…`)}
                    onPress={LanguagePickerUi.openControl(contentLanguagePrefsControl)}
                  >
                    <Toggle.Panel adjacent=#leading>
                      <Toggle.PanelIcon icon=SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded" />
                      <Toggle.PanelText>
                        {Lingui.trans(Lingui.msg({message: "Add more languages…"}))}
                      </Toggle.PanelText>
                    </Toggle.Panel>
                  </SettingsScreenUi.Button>
                </Toggle.PanelGroup>
              </Toggle.Group>
            </Bindings.NativeView>
            <LanguageSelectDialog
              control=contentLanguagePrefsControl
              titleText={Lingui.trans(Lingui.msg({message: "Select content languages"}))}
              subtitleText={Lingui.trans(
                Lingui.msg({
                  message: "If none are selected, all languages will be shown in your feeds.",
                }),
              )}
              currentLanguages=contentLanguages
              onSelectLanguages={languages => {
                setContentLanguages(languages)
                setRecentLanguages(recent => [...recent, ...languages]->Set.fromArray->Set.toArray)
              }}
            />
          </Bindings.NativeView>
        </SettingsList.GroupComponent>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
