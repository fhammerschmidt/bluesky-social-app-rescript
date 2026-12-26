module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {key?: string}

let \"ThreadPreferencesScreen" = React.component((_props: props) => {
  let theme = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {sort, setSort, view, setView} = UseThreadPreferences.useThreadPreferences(
    Some({save: Nullable.make(true)}),
  )
  <SettingsScreenUi.Screen testID="threadPreferencesScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Thread Preferences"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.GroupComponent>
          <SettingsList.ItemIconComponent icon=SvgIconBubble.\"Bubbles_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Sort replies"}))}
          </SettingsList.ItemTextComponent>
          <NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.gapMd])}>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.flex1,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Sort replies to the same post by:"}))}
            </RescriptUi.Text>
            <SettingsActivityUi.RadioGroup
              kind=#radio
              label={l(Lingui.msgTag`Sort replies by`)}
              values={JsValue.isTruthy(sort) ? [Some(sort :> string)] : []}
              onChange={values => setSort(UseThreadPreferences.normalizeSort(values[0]) :> string)}
            >
              <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.flex1])}>
                <SettingsFeedUi.ThreadRadioItem
                  name="top" label={l(Lingui.msgTag`Top replies first`)}
                >
                  <SettingsActivityUi.Radio />
                  <SettingsFeedUi.ThreadRadioLabel>
                    {Lingui.trans(Lingui.msg({message: "Top replies first"}))}
                  </SettingsFeedUi.ThreadRadioLabel>
                </SettingsFeedUi.ThreadRadioItem>
                <SettingsFeedUi.ThreadRadioItem
                  name="oldest" label={l(Lingui.msgTag`Oldest replies first`)}
                >
                  <SettingsActivityUi.Radio />
                  <SettingsFeedUi.ThreadRadioLabel>
                    {Lingui.trans(Lingui.msg({message: "Oldest replies first"}))}
                  </SettingsFeedUi.ThreadRadioLabel>
                </SettingsFeedUi.ThreadRadioItem>
                <SettingsFeedUi.ThreadRadioItem
                  name="newest" label={l(Lingui.msgTag`Newest replies first`)}
                >
                  <SettingsActivityUi.Radio />
                  <SettingsFeedUi.ThreadRadioLabel>
                    {Lingui.trans(Lingui.msg({message: "Newest replies first"}))}
                  </SettingsFeedUi.ThreadRadioLabel>
                </SettingsFeedUi.ThreadRadioItem>
              </NativeView>
            </SettingsActivityUi.RadioGroup>
          </NativeView>
        </SettingsList.GroupComponent>
        <SettingsList.GroupComponent>
          <SettingsList.ItemIconComponent icon=SvgIconTree.\"Tree_Stroke2_Corner0_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Tree view"}))}
          </SettingsList.ItemTextComponent>
          <SettingsScreenUi.Toggle.Item
            kind=#checkbox
            name="threaded-mode"
            label={l(Lingui.msgTag`Tree view`)}
            value={view == #tree}
            onChange={value =>
              setView(UseThreadPreferences.normalizeView({treeViewEnabled: value}))}
            style={Style.Array([RescriptUi.wFull, RescriptUi.gapMd])}
          >
            <SettingsScreenUi.Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
              {Lingui.trans(Lingui.msg({message: "Show post replies in a threaded tree view"}))}
            </SettingsScreenUi.Toggle.LabelText>
            <SettingsScreenUi.Toggle.Platform />
          </SettingsScreenUi.Toggle.Item>
        </SettingsList.GroupComponent>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
