module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Admonition = SettingsAccountUi.Admonition

module NotificationDeclaration = {
  type props = {data: Nullable.t<SettingsAccountUi.declarationData>, isError: bool}

  let make = React.component(({data, isError}: props) => {
    if isError {
      Lingui.trans(Lingui.msg({message: "Error loading preference"}))
    } else {
      switch data
      ->Nullable.toOption
      ->Option.flatMap(data => data.value->Nullable.toOption)
      ->Option.flatMap(value => value.allowSubscriptions->Nullable.toOption) {
      | Some("mutuals") => Lingui.trans(Lingui.msg({message: "Only followers who I follow"}))
      | Some("none") => Lingui.trans(Lingui.msg({message: "No one", context: "enable for"}))
      | _ => Lingui.trans(Lingui.msg({message: "Anyone who follows me"}))
      }
    }
  })
}

type props = {key?: string}

let \"PrivacyAndSecuritySettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let appPasswords = AppPasswordQueries.useAppPasswordsQuery()->Bindings.ReactQuery.fullNullableData
  let {currentAccount} = SettingsAccountUi.useSession()
  let {
    data: notificationDeclaration,
    isPending,
    isError,
  } = SettingsAccountUi.useNotificationDeclarationQuery()
  let hasEmail2FA =
    currentAccount
    ->Nullable.toOption
    ->Option.mapOr(false, account => Bindings.JsValue.isTruthy(account.emailAuthFactor))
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
        <SettingsList.ItemComponent>
          <SettingsList.ItemIconComponent
            icon=SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded"
            color=?{hasEmail2FA ? Some(t.palette.primary_500) : None}
          />
          <SettingsList.ItemTextComponent>
            {hasEmail2FA
              ? Lingui.trans(Lingui.msg({message: "Email 2FA enabled"}))
              : Lingui.trans(Lingui.msg({message: "Two-factor authentication (2FA)"}))}
          </SettingsList.ItemTextComponent>
          <SettingsAccountUi.Email2FAToggle />
        </SettingsList.ItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/app-passwords")} label={l(Lingui.msgTag`App passwords`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconKey.\"Key_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "App passwords"}))}
          </SettingsList.ItemTextComponent>
          {switch appPasswords {
          | Nullable.Value(passwords) if passwords->Array.length > 0 =>
            <SettingsList.BadgeTextComponent>
              {React.int(passwords->Array.length)}
            </SettingsList.BadgeTextComponent>
          | _ => React.null
          }}
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          label={l(Lingui.msgTag`Settings for allowing others to be notified of your posts`)}
          to={SettingsList.Route({screen: #ActivityPrivacySettings})}
          contentContainerStyle={Style.Array([SettingsAccountUi.alignStart])}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconBellRinging.\"BellRinging_Stroke2_Corner0_Rounded"
          />
          <ItemTextWithSubtitle
            titleText={Lingui.trans(
              Lingui.msg({message: "Allow others to be notified of your posts"}),
            )}
            subtitleText={<NotificationDeclaration data=notificationDeclaration isError />}
            showSkeleton=isPending
          />
        </SettingsList.LinkItemComponent>
        <SettingsList.DividerComponent />
        <SettingsList.ItemComponent style={Style.Array([SettingsAccountUi.alignStart])}>
          <SettingsList.ItemIconComponent
            icon=SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"
          />
          <SettingsAccountUi.AlgoVisibilityOptOut />
        </SettingsList.ItemComponent>
        <SettingsList.ItemComponent style={Style.Array([SettingsAccountUi.alignStart])}>
          <SettingsList.ItemIconComponent
            icon=SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded"
          />
          <SettingsAccountUi.PwiOptOut />
        </SettingsList.ItemComponent>
        <SettingsList.ItemComponent>
          <Admonition.Outer kind=#tip style={Style.Array([RescriptUi.flex1])}>
            <Admonition.Row>
              <Admonition.Icon />
              <Admonition.Content>
                <Admonition.Text>
                  {Lingui.trans(
                    Lingui.msg({
                      message: "Note: Bluesky is part of the Atmosphere, an open public network. These settings ask other apps and websites to limit your visibility, but they can choose not to. Your public content may still appear elsewhere.",
                    }),
                  )}
                </Admonition.Text>
                <Admonition.Text>
                  <SettingsAccountUi.InlineLinkText
                    label={l(Lingui.msgTag`Learn more about what is public on Bluesky.`)}
                    to="https://blueskyweb.zendesk.com/hc/en-us/articles/15835264007693-Data-Privacy"
                  >
                    {Lingui.trans(
                      Lingui.msg({message: "Learn more about what is public on Bluesky."}),
                    )}
                  </SettingsAccountUi.InlineLinkText>
                </Admonition.Text>
              </Admonition.Content>
            </Admonition.Row>
          </Admonition.Outer>
        </SettingsList.ItemComponent>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
