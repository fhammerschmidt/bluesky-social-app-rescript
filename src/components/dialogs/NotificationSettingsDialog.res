module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/alf") @scope("atoms") external mbMd: Style.t = "mb_md"

module DoneButton = {
  type props = {
    color: [#primary],
    size: [#large],
    label: string,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type innerProps = {
  control: BadgeUi.dialogControl,
  name: NotificationPreferencesUi.name,
  syncOthers: option<array<NotificationPreferencesUi.name>>,
  titleText: React.element,
  subtitleText: React.element,
  allowDisableInApp: bool,
}

module Inner = {
  let make = React.component((
    {control, name, syncOthers, titleText, subtitleText, allowDisableInApp}: innerProps,
  ) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let isChat = NotificationPreferencesUi.isChatPreferenceName(name)
    let appQuery = NotificationPreferencesUi.useNotificationSettingsQuery({enabled: !isChat})
    let chatQuery = NotificationPreferencesUi.useChatNotificationSettingsQuery({enabled: isChat})
    let isError = isChat ? chatQuery.isError : appQuery.isError
    let preference =
      (isChat ? chatQuery.data : appQuery.data)
      ->Nullable.toOption
      ->Option.flatMap(data => data->Dict.get(name :> string))
    <>
      {React.jsx(VerificationUi.DialogHandle.make, dict{})}
      <BadgeUi.DialogScrollableInner
        label={l(Lingui.msgTag`Notification settings`)}
        style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400)}))}
      >
        <SettingsList.ContainerComponent>
          <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs, mbMd])}>
            <RescriptUi.Text
              style={Style.Array([RescriptUi.fontSemiBold, ItemTextWithSubtitle.textLg])}
            >
              {titleText}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                Style.Object(t.atoms.text_contrast_medium),
                RescriptUi.leadingSnug,
              ])}
            >
              {subtitleText}
            </RescriptUi.Text>
          </Bindings.NativeView>
          {isError
            ? <Bindings.NativeView style={Style.Array([RescriptUi.mtMd])}>
                <SettingsActivityUi.Error kind=#error>
                  {Lingui.trans(Lingui.msg({message: "Failed to load notification settings."}))}
                </SettingsActivityUi.Error>
              </Bindings.NativeView>
            : <PreferenceControls
                name syncOthers=?syncOthers preference=?preference allowDisableInApp
              />}
        </SettingsList.ContainerComponent>
        {React.jsx(VerificationUi.DialogClose.make, dict{})}
        {isNative
          ? <DoneButton
              color=#primary
              size=#large
              label={l(Lingui.msgTag`Close dialog`)}
              onPress={() => control->BadgeUi.close}
              style={Style.Array([RescriptUi.mtMd])}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Done"}))}</BadgeUi.ButtonText>
            </DoneButton>
          : React.null}
      </BadgeUi.DialogScrollableInner>
    </>
  })
}

let \"NotificationSettingsDialog" = React.component((
  {
    control,
    name,
    ?syncOthers,
    titleText,
    subtitleText,
    ?allowDisableInApp,
  }: NotificationPreferencesUi.dialogProps,
) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <Inner
      control
      name
      syncOthers
      titleText
      subtitleText
      allowDisableInApp={allowDisableInApp->Option.getOr(true)}
    />
  </BadgeUi.DialogOuter>
)

let make = \"NotificationSettingsDialog"
