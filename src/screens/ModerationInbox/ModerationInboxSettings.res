module Q = ModerationInboxQueries
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Toggle = SettingsScreenUi.Toggle
module Header = LayoutHeaderUi

// Preserve the same native object spread and explicit undefined overrides in
// pending settings, without rebuilding only the known preference fields.
external preferenceFields: Nullable.t<Q.preferences> => dict<unknown> = "%identity"
external variableFields: Nullable.t<Q.preferenceInput> => dict<unknown> = "%identity"
@get_index external optionalBool: (dict<unknown>, string) => Nullable.t<bool> = ""

module Loader = {
  type props = {}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module NotificationToggle = {
  type props = {
    name: string,
    label: string,
    description: string,
    disabled: bool,
    loading: bool,
    value: bool,
    onChange: bool => unit,
  }

  let \"NotificationToggle" = React.component((
    {name, label, description, disabled, loading, value, onChange}: props,
  ) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let accessibilityLabel = Bindings.JsValue.isTruthy(description)
      ? l(Lingui.msgTag`${Lingui.Text(label)}. ${Lingui.Text(description)}`)
      : label
    let content =
      <SettingsList.ItemComponent>
        <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.fontMedium,
              disabled ? Style.Object(RescriptUi.textContrastLow(t.atoms)) : Style.Undefined,
            ])}
          >
            {React.string(label)}
          </RescriptUi.Text>
          {Bindings.JsValue.isTruthy(description)
            ? <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  RescriptUi.leadingSnug,
                  disabled
                    ? Style.Object(RescriptUi.textContrastLow(t.atoms))
                    : Style.Object(t.atoms.text_contrast_medium),
                ])}
              >
                {React.string(description)}
              </RescriptUi.Text>
            : Bindings.ReactElements.undefined}
        </Bindings.NativeView>
        {loading ? <Loader /> : <Toggle.Platform />}
      </SettingsList.ItemComponent>
    if loading {
      <Bindings.NativeView
        testID=name
        accessible=true
        accessibilityLabel
        accessibilityHint={l(Lingui.msgTag`Loading notification settings`)}
        accessibilityState={{busy: true}}
      >
        {content}
      </Bindings.NativeView>
    } else {
      <Toggle.Item testID=name kind=#checkbox name label=accessibilityLabel value disabled onChange>
        {content}
      </Toggle.Item>
    }
  })

  let make = \"NotificationToggle"
}

@react.component
let make = () => {
  let {translate: l} = Lingui.useLingui()
  let preferencesQuery = Q.useModerationInboxNotificationPreferencesQuery()
  let updatePreferences = Q.useUpdateModerationInboxNotificationPreferencesMutation()
  let preferences = preferencesQuery.data->Nullable.toOption->Option.map(data => data.preferences)
  let raw = preferences->Option.map(Nullable.make)->Option.getOr(Nullable.undefined)
  let isDisabled =
    !Bindings.JsValue.isTruthy(preferences) ||
    preferencesQuery.isError ||
    updatePreferences.isPending
  let displayedPreferences = if updatePreferences.isPending {
    dict{...preferenceFields(raw), ...variableFields(updatePreferences.variables)}
  } else {
    preferenceFields(raw)
  }
  let displayed = name =>
    Bindings.JsValue.isTruthy(displayedPreferences)
      ? optionalBool(displayedPreferences, name)->Nullable.toOption->Option.getOr(false)
      : false
  let onChangePreference = (key, value) => {
    if !isDisabled {
      updatePreferences.mutate(
        switch key {
        | #reports => {Q.reports: value}
        | #account => {Q.account: value}
        | #labels => {Q.labels: value}
        },
      )
      ()
    }
  }
  <Header.Screen testID="moderationInboxSettingsScreen">
    <Header.Outer>
      <Header.BackButton />
      <Header.Content align=#left>
        <Header.TitleText>
          {Lingui.trans(Lingui.msgTag`Moderation inbox settings`)}
        </Header.TitleText>
      </Header.Content>
      <Header.Slot />
    </Header.Outer>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        {preferencesQuery.isError
          ? <ListMembersUi.ErrorMessage
              message={l(Lingui.msgTag`Failed to load notification settings.`)}
              onPressTryAgain={Some(() => preferencesQuery.refetch()->ignore)}
            />
          : React.null}
        <NotificationToggle
          name="reports-notifications"
          label={l(
            Lingui.msg({
              context: "moderation-inbox-setting",
              message: "Your reports notifications",
            }),
          )}
          description={l(
            Lingui.msg({
              context: "moderation-inbox-setting",
              message: "Get notified about your report outcomes.",
            }),
          )}
          disabled=isDisabled
          loading=preferencesQuery.isLoading
          value={displayed("reports")}
          onChange={value => onChangePreference(#reports, value)}
        />
        <NotificationToggle
          name="account-notifications"
          label={l(
            Lingui.msg({
              context: "moderation-inbox-setting",
              message: "Your account notifications",
            }),
          )}
          description={l(
            Lingui.msg({
              context: "moderation-inbox-setting",
              message: "Get notified about actions taken against you.",
            }),
          )}
          disabled=isDisabled
          loading=preferencesQuery.isLoading
          value={displayed("account")}
          onChange={value => onChangePreference(#account, value)}
        />
        <NotificationToggle
          name="labels-notifications"
          label={l(
            Lingui.msg({
              context: "moderation-inbox-setting",
              message: "Account labeling notifications",
            }),
          )}
          description={l(
            Lingui.msg({
              context: "moderation-inbox-setting",
              message: "Get notified when a label is added to your account and posts.",
            }),
          )}
          disabled=isDisabled
          loading=preferencesQuery.isLoading
          value={displayed("labels")}
          onChange={value => onChangePreference(#labels, value)}
        />
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </Header.Screen>
}

let \"ModerationInboxSettingsScreen" = make
