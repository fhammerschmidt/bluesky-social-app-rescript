module Style = NativeStyle
module Lingui = Bindings.Lingui

type name = NotificationPreferencesUi.name
type preference = NotificationPreferencesUi.preference

type innerProps = {
  name: name,
  syncOthers: option<array<name>>,
  preference: preference,
  allowDisableInApp: bool,
}

let updateOthers = (name: name, syncOthers: array<name>, preference) =>
  [(name :> string, preference)]
  ->Array.concat(syncOthers->Array.map(name => (name :> string, preference)))
  ->Dict.fromArray

let \"Inner" = React.component(({name, syncOthers, preference, allowDisableInApp}: innerProps) => {
  let syncOthers = syncOthers->Option.getOr([])
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {mutate} = NotificationPreferencesUi.useNotificationSettingsUpdateMutation()
  let channels = React.useMemo1(() => {
    let arr = []
    if JsObject.hasProperty(preference, "list") && NotificationPreferencesUi.list(preference) {
      arr->Array.push("list")->ignore
    }
    if NotificationPreferencesUi.push(preference) {
      arr->Array.push("push")->ignore
    }
    arr
  }, [preference])
  let onChangeChannels = change => {
    let newPreference = dict{
      ...preference,
      ...Bindings.JsObject.hasProperty(preference, "list")
        ? dict{"list": JsValue.toUnknown(change->Array.includes("list"))}
        : dict{},
      "push": JsValue.toUnknown(change->Array.includes("push")),
    }
    let metrics = dict{
      "name": JsValue.toUnknown(name :> string),
      "push": JsValue.toUnknown(NotificationPreferencesUi.push(newPreference)),
    }
    if JsObject.hasProperty(newPreference, "list") {
      metrics->Dict.set("list", JsValue.toUnknown(NotificationPreferencesUi.list(newPreference)))
    }
    ax->PostUi.metric("activityPreference:changeChannels", metrics)
    mutate(updateOthers(name, syncOthers, newPreference))
  }
  let onChangeFilter = values => {
    let change = switch values[0] {
    | Some("all") => "all"
    | Some("follows") => "follows"
    | _ => JsError.throwWithMessage("Invalid filter")
    }
    let newPreference = dict{...preference, "include": JsValue.toUnknown(change)}
    ax->PostUi.metric(
      "activityPreference:changeFilter",
      dict{
        "name": JsValue.toUnknown(name :> string),
        "value": JsValue.toUnknown(change),
      },
    )
    mutate(updateOthers(name, syncOthers, newPreference))
  }
  <NativeView style={Style.Array([RescriptUi.gapSm])}>
    <SettingsScreenUi.Toggle.Group
      kind=#checkbox
      label={l(Lingui.msgTag`Select your preferred notification channels`)}
      values=channels
      onChange=onChangeChannels
    >
      <NativeView style={Style.Array([RescriptUi.gapSm])}>
        <SettingsActivityUi.RadioItem
          label={l(Lingui.msgTag`Receive push notifications`)}
          name="push"
          style={Style.Array([
            SettingsActivityUi.pyXs,
            RescriptUi.platform({
              native: Style.Array([SettingsFeedUi.justifyBetween]),
              web: Style.Array([RescriptUi.flexRowReverse, RescriptUi.gapSm]),
            }),
          ])}
        >
          <SettingsScreenUi.Toggle.LabelText
            style={Style.Array([
              Style.Object(t.atoms.text),
              SettingsList.fontNormal,
              RescriptUi.textMd,
              RescriptUi.flex1,
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Push notifications"}))}
          </SettingsScreenUi.Toggle.LabelText>
          <SettingsScreenUi.Toggle.Platform />
        </SettingsActivityUi.RadioItem>
        {allowDisableInApp && JsObject.hasProperty(preference, "list")
          ? <SettingsActivityUi.RadioItem
              label={l(Lingui.msgTag`Receive in-app notifications`)}
              name="list"
              style={Style.Array([
                SettingsActivityUi.pyXs,
                RescriptUi.platform({
                  native: Style.Array([SettingsFeedUi.justifyBetween]),
                  web: Style.Array([RescriptUi.flexRowReverse, RescriptUi.gapSm]),
                }),
              ])}
            >
              <SettingsScreenUi.Toggle.LabelText
                style={Style.Array([
                  Style.Object(t.atoms.text),
                  SettingsList.fontNormal,
                  RescriptUi.textMd,
                  RescriptUi.flex1,
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "In-app notifications"}))}
              </SettingsScreenUi.Toggle.LabelText>
              <SettingsScreenUi.Toggle.Platform />
            </SettingsActivityUi.RadioItem>
          : React.null}
      </NativeView>
    </SettingsScreenUi.Toggle.Group>
    {JsObject.hasProperty(preference, "include")
      ? <>
          <SettingsList.DividerComponent />
          <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textMd])}>
            {Lingui.trans(
              Lingui.msg({comment: "Filter who you receive notifications from", message: "From"}),
            )}
          </RescriptUi.Text>
          <SettingsActivityUi.RadioGroup
            kind=#radio
            label={l(Lingui.msgTag`Filter who you receive notifications from`)}
            values={[NotificationPreferencesUi.includeValue(preference)]}
            onChange=onChangeFilter
            disabled={channels->Array.length == 0}
          >
            <NativeView style={Style.Array([RescriptUi.gapSm])}>
              <NotificationPreferencesUi.FilterItem
                highlightRow=true label={l(Lingui.msgTag`Everyone`)} name="all"
              >
                {({selected}) =>
                  <InviteLinkUi.RadioWithLabel label={l(Lingui.msgTag`Everyone`)} selected />}
              </NotificationPreferencesUi.FilterItem>
              <NotificationPreferencesUi.FilterItem
                highlightRow=true label={l(Lingui.msgTag`People I follow`)} name="follows"
              >
                {({selected}) =>
                  <InviteLinkUi.RadioWithLabel
                    label={l(Lingui.msgTag`People I follow`)} selected
                  />}
              </NotificationPreferencesUi.FilterItem>
            </NativeView>
          </SettingsActivityUi.RadioGroup>
        </>
      : React.null}
  </NativeView>
})

module InnerComponent = {
  let make = \"Inner"
}

type props = {
  name: name,
  syncOthers?: array<name>,
  preference?: preference,
  allowDisableInApp?: bool,
}

let \"PreferenceControls" = React.component((
  {name, ?syncOthers, ?preference, ?allowDisableInApp}: props,
) =>
  switch preference {
  | Some(preference) if JsValue.isTruthy(preference) =>
    <InnerComponent
      name syncOthers preference allowDisableInApp={allowDisableInApp->Option.getOr(true)}
    />
  | _ =>
    <NativeView
      style={Style.Array([RescriptUi.wFull, SettingsActivityUi.pt5xl, RescriptUi.alignCenter])}
    >
      <SettingsActivityUi.Loader size=#xl />
    </NativeView>
  }
)

let make = \"PreferenceControls"
