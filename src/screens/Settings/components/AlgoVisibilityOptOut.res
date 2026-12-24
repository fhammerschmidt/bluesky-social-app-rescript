module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let \"AlgoVisibilityOptOut" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {data, isPending: isQueryPending} = SettingsPrivacyControlsUi.useContentVisibilityQuery()
  let updateContentVisibility = SettingsPrivacyControlsUi.useContentVisibilityMutation()
  let isOptedOut = switch data {
  | Nullable.Value(data) =>
    switch data.hideFromAlgorithmicRecommendations {
    | Nullable.Value(value) => value
    | _ => false
    }
  | _ => false
  }
  let canToggle = !isQueryPending && !updateContentVisibility.isPending
  <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapSm])}>
    <SettingsScreenUi.Toggle.Item
      name="algorithmic_visibility"
      disabled={!canToggle}
      value=isOptedOut
      onChange={hide => updateContentVisibility.mutate(hide)}
      label={l(Lingui.msgTag`Ask apps to hide my posts from algorithmic recommendations`)}
      style={Style.Array([RescriptUi.wFull])}
    >
      <SettingsScreenUi.Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
        {Lingui.trans(
          Lingui.msg({message: "Ask apps to hide my posts from algorithmic recommendations"}),
        )}
      </SettingsScreenUi.Toggle.LabelText>
      <SettingsScreenUi.Toggle.Platform />
    </SettingsScreenUi.Toggle.Item>
    <RescriptUi.Text
      style={Style.Array([RescriptUi.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
    >
      {Lingui.trans(
        Lingui.msg({
          message: "On Bluesky, this means your posts will only appear in the Discover feed to people who follow you. Other apps can choose to use this preference in their own algorithmic recommendations.",
        }),
      )}
    </RescriptUi.Text>
  </Bindings.NativeView>
})

let make = \"AlgoVisibilityOptOut"
