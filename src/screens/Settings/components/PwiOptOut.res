module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let hasOptOut = profile =>
  switch profile {
  | Nullable.Value(profile) =>
    switch Bindings.ProfileModeration.labels(profile) {
    | Nullable.Value(labels) => labels->Array.some(label => label.value == "!no-unauthenticated")
    | _ => false
    }
  | _ => false
  }

let \"PwiOptOut" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {currentAccount} = SettingsAccountUi.useSession()
  let {data: profile} = SettingsAccountUi.useProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
  })
  let updateProfile = SettingsPrivacyControlsUi.useProfileUpdateMutation()
  let isOptedOut = hasOptOut(profile)
  let canToggle = Bindings.JsValue.isTruthy(profile) && !updateProfile.isPending
  let onToggleOptOut = React.useCallback2((_ignored: bool) =>
    switch profile {
    | Nullable.Value(profile) =>
      let wasAdded = ref(false)
      updateProfile.mutate({
        profile,
        updates: existing => {
          let labels = switch LexiconBindings.asMatch(
            LexiconBindings.selfLabels,
            SettingsPrivacyControlsUi.recordLabels(existing),
          ) {
          | Nullable.Value(labels) => labels
          | _ => {LexiconBindings.tag: "com.atproto.label.defs#selfLabels", values: []}
          }
          let hasLabel = labels.values->Array.some(label => label.val == "!no-unauthenticated")
          if hasLabel {
            wasAdded := false
            LexiconBindings.setLabelValues(
              labels,
              labels.values->Array.filter(label => label.val != "!no-unauthenticated"),
            )
          } else {
            wasAdded := true
            labels.values->Array.push({LexiconBindings.val: "!no-unauthenticated"})->ignore
          }
          if labels.values->Array.length == 0 {
            if !Bindings.JsObject.deleteProperty(existing, "labels") {
              JsError.TypeError.throwWithMessage("Cannot delete property 'labels' of #<Object>")
            }
          } else {
            SettingsPrivacyControlsUi.setRecordLabels(existing, labels)
          }
          existing
        },
        checkCommitted: profile =>
          Bindings.JsValue.isTruthy(profile) && hasOptOut(profile) == wasAdded.contents,
      })
    | _ => ()
    }
  , (updateProfile, profile))
  <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapSm])}>
    <SettingsScreenUi.Toggle.Item
      name="logged_out_visibility"
      disabled={!canToggle || updateProfile.isPending}
      value=isOptedOut
      onChange=onToggleOptOut
      label={l(Lingui.msgTag`Ask apps and sites not to show my account to logged-out users`)}
      style={Style.Array([RescriptUi.wFull])}
    >
      <SettingsScreenUi.Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
        {Lingui.trans(
          Lingui.msg({message: "Ask apps and sites not to show my account to logged-out users"}),
        )}
      </SettingsScreenUi.Toggle.LabelText>
      <SettingsScreenUi.Toggle.Platform />
    </SettingsScreenUi.Toggle.Item>
    <RescriptUi.Text
      style={Style.Array([RescriptUi.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
    >
      {Lingui.trans(
        Lingui.msg({
          message: "Bluesky will not show your account to logged-out users and will ask other apps to do the same. Other apps may not honor this request. It doesn't make your account private.",
        }),
      )}
    </RescriptUi.Text>
  </Bindings.NativeView>
})

let make = \"PwiOptOut"
