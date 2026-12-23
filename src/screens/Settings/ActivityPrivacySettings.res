module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type innerProps = {notificationDeclaration: SettingsActivityUi.declarationData}

let \"Inner" = React.component(({notificationDeclaration}: innerProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {mutate} = SettingsActivityUi.useNotificationDeclarationMutation()
  let itemStyle = Style.Array([RescriptUi.flexRow, SettingsActivityUi.pyXs, RescriptUi.gapSm])
  let textStyle = Style.Array([
    Style.Object(t.atoms.text),
    SettingsList.fontNormal,
    RescriptUi.textMd,
  ])
  <SettingsActivityUi.RadioGroup
    kind=#radio
    label={l(Lingui.msgTag`Filter who can opt to receive notifications for your activity`)}
    values={[notificationDeclaration.value.allowSubscriptions]}
    onChange={values =>
      mutate({tag: "app.bsky.notification.declaration", allowSubscriptions: values[0]})}
  >
    <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
      <SettingsActivityUi.RadioItem
        label={l(Lingui.msgTag`Anyone who follows me`)} name="followers" style=itemStyle
      >
        <SettingsActivityUi.Radio />
        <SettingsScreenUi.Toggle.LabelText style=textStyle>
          {Lingui.trans(Lingui.msg({message: "Anyone who follows me"}))}
        </SettingsScreenUi.Toggle.LabelText>
      </SettingsActivityUi.RadioItem>
      <SettingsActivityUi.RadioItem
        label={l(Lingui.msgTag`Only followers who I follow`)} name="mutuals" style=itemStyle
      >
        <SettingsActivityUi.Radio />
        <SettingsScreenUi.Toggle.LabelText style=textStyle>
          {Lingui.trans(Lingui.msg({message: "Only followers who I follow"}))}
        </SettingsScreenUi.Toggle.LabelText>
      </SettingsActivityUi.RadioItem>
      <SettingsActivityUi.RadioItem
        label={l(Lingui.msg({context: "enable for", message: "No one"}))}
        name="none"
        style=itemStyle
      >
        <SettingsActivityUi.Radio />
        <SettingsScreenUi.Toggle.LabelText style=textStyle>
          {Lingui.trans(Lingui.msg({context: "enable for", message: "No one"}))}
        </SettingsScreenUi.Toggle.LabelText>
      </SettingsActivityUi.RadioItem>
    </Bindings.NativeView>
  </SettingsActivityUi.RadioGroup>
})

module InnerComponent = {
  let make = \"Inner"
}

type props = {key?: string}

let \"ActivityPrivacySettingsScreen" = React.component((_props: props) => {
  let {data, isPending, isError} = SettingsActivityUi.useNotificationDeclarationQuery()
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Privacy and Security"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.ItemComponent style={Style.Array([SettingsAccountUi.alignStart])}>
          <SettingsList.ItemIconComponent
            icon=SvgIconBellRinging.\"BellRinging_Stroke2_Corner0_Rounded"
          />
          <ItemTextWithSubtitle
            bold=true
            titleText={Lingui.trans(
              Lingui.msg({message: "Allow others to be notified of your posts"}),
            )}
            subtitleText={Lingui.trans(
              Lingui.msg({
                message: "This feature allows users to receive notifications for your new posts and replies. Who do you want to enable this for?",
              }),
            )}
          />
        </SettingsList.ItemComponent>
        <Bindings.NativeView style={Style.Array([SettingsAccountUi.pxXl, SettingsActivityUi.ptMd])}>
          {if isError {
            <SettingsActivityUi.Error kind=#error>
              {Lingui.trans(Lingui.msg({message: "Failed to load preference."}))}
            </SettingsActivityUi.Error>
          } else if isPending {
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.wFull,
                SettingsActivityUi.pt5xl,
                RescriptUi.alignCenter,
              ])}
            >
              <SettingsActivityUi.Loader size=#xl />
            </Bindings.NativeView>
          } else {
            <InnerComponent notificationDeclaration=data />
          }}
        </Bindings.NativeView>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
