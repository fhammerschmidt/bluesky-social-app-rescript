module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module PrefSelector = {
  type props = {source: EmbedPlayer.source, label: string}

  let make = React.component(({source, label}: props) => {
    let setExternalEmbedPref = ExternalMediaPrefs.useSetExternalEmbedPref()
    let sources = ExternalMediaPrefs.useExternalEmbedsPrefs()
    let isShown =
      sources->Nullable.toOption->Option.flatMap(prefs => prefs->Dict.get(source :> string)) ==
        Some(#show)
    <SettingsScreenUi.Toggle.Item
      name=label
      label
      kind=#checkbox
      value=isShown
      onChange={_ => setExternalEmbedPref(source, isShown ? #hide : #show)}
      style={Style.Array([
        RescriptUi.flex1,
        SettingsList.pyMd,
        RescriptUi.native(Style.Array([SettingsFeedUi.justifyBetween, RescriptUi.flexRowReverse])),
      ])}
    >
      <SettingsScreenUi.Toggle.Platform />
      <SettingsScreenUi.Toggle.LabelText style={Style.Array([RescriptUi.textMd])}>
        {React.string(label)}
      </SettingsScreenUi.Toggle.LabelText>
    </SettingsScreenUi.Toggle.Item>
  })
}

let nativeDivider = () =>
  SettingsFeedUi.nativeElement(
    <SettingsList.DividerComponent style={Style.Array([SettingsFeedUi.my0])} />,
  )

type props = {key?: string}

let \"ExternalMediaPreferencesScreen" = React.component((_props: props) =>
  <SettingsScreenUi.Screen testID="externalMediaPreferencesScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "External Media Preferences"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.ItemComponent>
          <SettingsFeedUi.Tip kind=#info style={Style.Array([RescriptUi.flex1])}>
            {Lingui.trans(
              Lingui.msg({
                message: "External media may allow websites to collect information about you and your device. No information is sent or requested until you press the \"play\" button.",
              }),
            )}
          </SettingsFeedUi.Tip>
        </SettingsList.ItemComponent>
        <SettingsList.GroupComponent iconInset=false>
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Enable media players for"}))}
          </SettingsList.ItemTextComponent>
          <Bindings.NativeView style={Style.Array([SettingsFeedUi.mtSm, RescriptUi.wFull])}>
            {nativeDivider()}
            {EmbedPlayer.externalEmbedLabels
            ->SettingsFeedUi.labelEntries
            ->Array.filter(((source, _)) =>
              !(EmbedPlayer.exemptExternalEmbedSources->Set.has(source))
            )
            ->Array.map(((source, label)) =>
              <React.Fragment key={source :> string}>
                <PrefSelector source label key={source :> string} />
                {nativeDivider()}
              </React.Fragment>
            )
            ->React.array}
          </Bindings.NativeView>
        </SettingsList.GroupComponent>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
)
