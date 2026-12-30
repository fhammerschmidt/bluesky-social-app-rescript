module Style = NativeStyle

let \"AlgoVisibilityOptOut" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let theme = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let query = ContentVisibility.useContentVisibilityQuery()
  let updateContentVisibility = ContentVisibility.useContentVisibilityMutation()
  let isOptedOut = switch ReactQuery.fullDataObserved(query) {
  | Nullable.Value(data) => JsValue.isTruthy(data.hideFromAlgorithmicRecommendations)
  | _ => false
  }
  let canToggle = !ReactQuery.fullPendingObserved(query) && !updateContentVisibility.isPending
  <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapSm])}>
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
      style={Style.Array([RescriptUi.leadingSnug, Style.Object(theme.atoms.text_contrast_high)])}
    >
      {Lingui.trans(
        Lingui.msg({
          message: "On Bluesky, this means your posts will only appear in the Discover feed to people who follow you. Other apps can choose to use this preference in their own algorithmic recommendations.",
        }),
      )}
    </RescriptUi.Text>
  </NativeView>
})

let make = \"AlgoVisibilityOptOut"
