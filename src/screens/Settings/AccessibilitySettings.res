module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Toggle = SettingsScreenUi.Toggle

@module("#/state/preferences")
external useRequireAltTextEnabled: unit => Nullable.t<bool> = "useRequireAltTextEnabled"

@module("#/state/preferences")
external useSetRequireAltTextEnabled: unit => bool => unit = "useSetRequireAltTextEnabled"

@module("#/state/preferences")
external useHapticsDisabled: unit => Nullable.t<bool> = "useHapticsDisabled"

@module("#/state/preferences")
external useSetHapticsDisabled: unit => bool => unit = "useSetHapticsDisabled"

@module("#/state/preferences/large-alt-badge")
external useLargeAltBadgeEnabled: unit => Nullable.t<bool> = "useLargeAltBadgeEnabled"

@module("#/state/preferences/large-alt-badge")
external useSetLargeAltBadgeEnabled: unit => bool => unit = "useSetLargeAltBadgeEnabled"

type props = {key?: string}

let \"AccessibilitySettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let requireAltTextEnabled = useRequireAltTextEnabled()
  let setRequireAltTextEnabled = useSetRequireAltTextEnabled()
  let hapticsDisabled = useHapticsDisabled()
  let setHapticsDisabled = useSetHapticsDisabled()
  let largeAltBadgeEnabled = useLargeAltBadgeEnabled()
  let setLargeAltBadgeEnabled = useSetLargeAltBadgeEnabled()
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Accessibility"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.GroupComponent contentContainerStyle={Style.Array([RescriptUi.gapSm])}>
          <SettingsList.ItemIconComponent
            icon=SvgIconAccessibility.\"Accessibility_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Alt text"}))}
          </SettingsList.ItemTextComponent>
          <Toggle.Item
            name="require_alt_text"
            label={l(Lingui.msgTag`Require alt text before posting`)}
            value={requireAltTextEnabled->Nullable.toOption->Option.getOr(false)}
            onChange={value => setRequireAltTextEnabled(value)}
            style={Style.Array([RescriptUi.wFull])}
          >
            <Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
              {Lingui.trans(Lingui.msg({message: "Require alt text before posting"}))}
            </Toggle.LabelText>
            <Toggle.Platform />
          </Toggle.Item>
          <Toggle.Item
            name="large_alt_badge"
            label={l(Lingui.msgTag`Display larger alt text badges`)}
            value={Bindings.JsValue.isTruthy(largeAltBadgeEnabled)}
            onChange={value => setLargeAltBadgeEnabled(value)}
            style={Style.Array([RescriptUi.wFull])}
          >
            <Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
              {Lingui.trans(Lingui.msg({message: "Display larger alt text badges"}))}
            </Toggle.LabelText>
            <Toggle.Platform />
          </Toggle.Item>
        </SettingsList.GroupComponent>
        {LanguagePickerUi.isNative
          ? <>
              <SettingsList.DividerComponent />
              <SettingsList.GroupComponent contentContainerStyle={Style.Array([RescriptUi.gapSm])}>
                <SettingsList.ItemIconComponent
                  icon=SvgIconHaptic.\"Haptic_Stroke2_Corner2_Rounded"
                />
                <SettingsList.ItemTextComponent>
                  {Lingui.trans(Lingui.msg({message: "Haptics"}))}
                </SettingsList.ItemTextComponent>
                <Toggle.Item
                  name="haptics"
                  label={l(Lingui.msgTag`Disable haptic feedback`)}
                  value={hapticsDisabled->Nullable.toOption->Option.getOr(false)}
                  onChange={value => setHapticsDisabled(value)}
                  style={Style.Array([RescriptUi.wFull])}
                >
                  <Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
                    {Lingui.trans(Lingui.msg({message: "Disable haptic feedback"}))}
                  </Toggle.LabelText>
                  <Toggle.Platform />
                </Toggle.Item>
              </SettingsList.GroupComponent>
            </>
          : React.null}
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
