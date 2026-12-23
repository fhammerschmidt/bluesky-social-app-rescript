module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type colorMode = [#light | #system | #dark]
type darkTheme = [#dim | #dark]
type fontFamily = [#system | #theme]

@unboxed
type fontScale =
  | @as("-2") MinusTwo
  | @as("-1") Smaller
  | @as("0") Default
  | @as("1") Larger
  | @as("2") PlusTwo

type prefs = {colorMode: colorMode, darkTheme: Nullable.t<darkTheme>}
type setters = {setColorMode: colorMode => unit, setDarkTheme: darkTheme => unit}

type fonts = {
  family: fontFamily,
  scale: fontScale,
  setFontFamily: fontFamily => unit,
  setFontScale: fontScale => unit,
}

type alf = {fonts: fonts}
@module("#/state/shell") external useThemePrefs: unit => prefs = "useThemePrefs"
@module("#/state/shell") external useSetThemePrefs: unit => setters = "useSetThemePrefs"
@module("#/alf") external useAlf: unit => alf = "useAlf"

type item<'value> = {label: string, name: 'value}

type toggleProps<'value> = {
  title: string,
  description?: string,
  icon: TEMPLATE.icon,
  items: array<item<'value>>,
  value: 'value,
  onChange: 'value => unit,
}

module AppearanceToggle = {
  let make = React.component((props: toggleProps<'value>) => {
    let {title, ?description, icon, items, value, onChange} = props
    let t = RescriptUi.useTheme()
    <>
      <SettingsList.GroupComponent
        contentContainerStyle={Style.Array([RescriptUi.gapSm])} iconInset=false
      >
        <SettingsList.ItemIconComponent icon />
        <SettingsList.ItemTextComponent>{React.string(title)}</SettingsList.ItemTextComponent>
        {switch description {
        | Some(description) if Bindings.JsValue.isTruthy(description) =>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.wFull,
            ])}
          >
            {React.string(description)}
          </RescriptUi.Text>
        | _ => React.null
        }}
        <SettingsScreenUi.Segmented.Root kind=#radio label=title value onChange>
          {React.array(
            items->Array.map(item =>
              <SettingsScreenUi.Segmented.Item
                key={String.make(item.name)} label=item.label value=item.name
              >
                <SettingsScreenUi.Segmented.ItemText>
                  {React.string(item.label)}
                </SettingsScreenUi.Segmented.ItemText>
              </SettingsScreenUi.Segmented.Item>
            ),
          )}
        </SettingsScreenUi.Segmented.Root>
      </SettingsList.GroupComponent>
    </>
  })
}

let \"AppearanceToggleButtonGroup" = AppearanceToggle.make

type props = {key?: string}

let \"AppearanceSettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let {fonts} = useAlf()
  let {colorMode, darkTheme} = useThemePrefs()
  let {setColorMode, setDarkTheme} = useSetThemePrefs()
  let onChangeAppearance = React.useCallback1(value => setColorMode(value), [setColorMode])
  let onChangeDarkTheme = React.useCallback1(value => setDarkTheme(value), [setDarkTheme])
  let onChangeFontFamily = React.useCallback1(value => fonts.setFontFamily(value), [fonts])
  let onChangeFontScale = React.useCallback1(value => fonts.setFontScale(value), [fonts])
  <Bindings.Reanimated.LayoutConfig skipExiting=true skipEntering=true>
    <SettingsScreenUi.Screen testID="preferencesThreadsScreen">
      <SettingsScreenUi.HeaderOuter>
        <SettingsScreenUi.BackButton />
        <SettingsScreenUi.HeaderContent>
          <SettingsScreenUi.TitleText>
            {Lingui.trans(Lingui.msg({message: "Appearance"}))}
          </SettingsScreenUi.TitleText>
        </SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.HeaderSlot />
      </SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.Content>
        <SettingsList.ContainerComponent>
          <AppearanceToggle
            title={l(Lingui.msgTag`Color mode`)}
            icon=SvgIconPhone.\"Phone_Stroke2_Corner0_Rounded"
            items={[
              {label: l(Lingui.msgTag`System`), name: #system},
              {label: l(Lingui.msgTag`Light`), name: #light},
              {label: l(Lingui.msgTag`Dark`), name: #dark},
            ]}
            value=colorMode
            onChange=onChangeAppearance
          />
          {colorMode != #light
            ? <Bindings.Reanimated.OptionalTransitionView
                entering={RescriptUi.nativeAnimation(Bindings.Reanimated.fadeInUp)}
                exiting={RescriptUi.nativeAnimation(Bindings.Reanimated.fadeOutUp)}
              >
                <AppearanceToggle
                  title={l(Lingui.msgTag`Dark theme`)}
                  icon=SvgIconMoon.\"Moon_Stroke2_Corner0_Rounded"
                  items={[
                    {label: l(Lingui.msgTag`Dim`), name: #dim},
                    {label: l(Lingui.msgTag`Dark`), name: #dark},
                  ]}
                  value={darkTheme->Nullable.toOption->Option.getOr(#dim)}
                  onChange=onChangeDarkTheme
                />
              </Bindings.Reanimated.OptionalTransitionView>
            : React.null}
          <Bindings.Reanimated.LayoutTransitionView
            layout={RescriptUi.nativeAnimation(Bindings.Reanimated.linearTransition)}
          >
            <SettingsList.DividerComponent />
            <AppearanceToggle
              title={l(Lingui.msgTag`Font`)}
              description={l(
                Lingui.msgTag`For the best experience, we recommend using the theme font.`,
              )}
              icon=SvgIconTitleCase.\"TitleCase_Stroke2_Corner0_Rounded"
              items={[
                {label: l(Lingui.msgTag`System`), name: #system},
                {label: l(Lingui.msgTag`Theme`), name: #theme},
              ]}
              value=fonts.family
              onChange=onChangeFontFamily
            />
            <AppearanceToggle
              title={l(Lingui.msgTag`Font size`)}
              icon=SvgIconTextSize.\"TextSize_Stroke2_Corner0_Rounded"
              items={[
                {label: l(Lingui.msgTag`Smaller`), name: Smaller},
                {label: l(Lingui.msgTag`Default`), name: Default},
                {label: l(Lingui.msgTag`Larger`), name: Larger},
              ]}
              value=fonts.scale
              onChange=onChangeFontScale
            />
          </Bindings.Reanimated.LayoutTransitionView>
        </SettingsList.ContainerComponent>
      </SettingsScreenUi.Content>
    </SettingsScreenUi.Screen>
  </Bindings.Reanimated.LayoutConfig>
})
