module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module AppPasswordCard = {
  type props = {appPassword: RescriptAtproto.AppPasswords.t}

  let make = React.component(({appPassword}: props) => {
    let t = RescriptUi.useTheme()
    let {i18n, translate: l} = Lingui.useLingui()
    let deleteControl = DraftUi.usePromptControl()
    let {mutateAsync: deleteMutation} = AppPasswordQueries.useAppPasswordDeleteMutation()
    let onDelete = React.useCallback3(async () => {
      await deleteMutation({name: appPassword.name})
      SettingsUtilityUi.showToast(
        l(Lingui.msg({message: "App password deleted", context: "toast"})),
      )
    }, (deleteMutation, appPassword.name, l))
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.border,
        SettingsUtilityUi.roundedSm,
        SettingsUtilityUi.pxMd,
        RescriptUi.pySm,
        Style.Object(t.atoms.bg_contrast_25),
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          SettingsFeedUi.justifyBetween,
          SettingsAccountUi.alignStart,
          RescriptUi.wFull,
          RescriptUi.gapSm,
        ])}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
          <RescriptUi.Text
            style={Style.Array([
              Style.Object(t.atoms.text),
              RescriptUi.textMd,
              RescriptUi.fontSemiBold,
            ])}
          >
            {React.string(appPassword.name)}
          </RescriptUi.Text>
          <RescriptUi.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
            {Lingui.trans(
              Lingui.msgTag`Created ${Lingui.Text(
                SettingsUtilityUi.formatDateTime(
                  i18n,
                  appPassword.createdAt,
                  {
                    year: #numeric,
                    month: #numeric,
                    day: #numeric,
                    hour: #"2-digit",
                    minute: #"2-digit",
                  },
                ),
              )}`,
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <SettingsUtilityUi.Button
          label={l(Lingui.msgTag`Delete app password`)}
          variant=#ghost
          color=#negative
          size=#small
          shape=#square
          style={Style.Array([SettingsUtilityUi.bgTransparent])}
          onPress={() => deleteControl->BadgeUi.openDialog}
        >
          <VerificationUi.ButtonIcon icon=SvgIconTrash.\"Trash_Stroke2_Corner2_Rounded" />
        </SettingsUtilityUi.Button>
      </Bindings.NativeView>
      {Bindings.JsValue.isTruthy(appPassword.privileged)
        ? <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.gapSm,
              RescriptUi.alignCenter,
              RescriptUi.mtMd,
            ])}
          >
            {React.jsx(
              SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
              dict{
                "style": Bindings.JsValue.toUnknown([
                  {"color": SettingsUtilityUi.yellow(t.palette)},
                ]),
              },
            )}
            <RescriptUi.Text style={Style.Object(t.atoms.text_contrast_high)}>
              {Lingui.trans(Lingui.msg({message: "Allows access to direct messages"}))}
            </RescriptUi.Text>
          </Bindings.NativeView>
        : React.null}
      <SettingsUtilityUi.DeletePrompt
        control=deleteControl
        title={l(Lingui.msgTag`Delete app password?`)}
        description={l(
          Lingui.msgTag`Are you sure you want to delete the app password "${Lingui.Text(
            appPassword.name,
          )}"?`,
        )}
        onConfirm=onDelete
        confirmButtonCta={l(Lingui.msgTag`Delete`)}
        confirmButtonColor=#negative
      />
    </Bindings.NativeView>
  })
}

type props = {key?: string}

let \"AppPasswordsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let query = AppPasswordQueries.useAppPasswordsQuery()
  let appPasswords = Bindings.ReactQuery.fullNullableData(query)
  let error = Bindings.ReactQuery.fullRawError(query)
  let createAppPasswordControl = BadgeUi.useDialogControl()
  <SettingsScreenUi.Screen testID="AppPasswordsScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "App Passwords"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      {Bindings.JsValue.isTruthy(error)
        ? <SettingsUtilityUi.ErrorScreen
            title={l(Lingui.msgTag`Oops!`)}
            message={l(Lingui.msgTag`There was an issue fetching your app passwords`)}
            details={SettingsUtilityUi.cleanError(error)}
          />
        : <SettingsList.ContainerComponent>
            <SettingsList.ItemComponent>
              <SettingsFeedUi.Tip kind=#tip style={Style.Array([RescriptUi.flex1])}>
                {Lingui.trans(
                  Lingui.msg({
                    message: "Use app passwords to sign in to other Bluesky clients without giving full access to your account or password.",
                  }),
                )}
              </SettingsFeedUi.Tip>
            </SettingsList.ItemComponent>
            <SettingsList.ItemComponent>
              <SettingsUtilityUi.Button
                label={l(Lingui.msgTag`Add App Password`)}
                size=#large
                color=#primary
                variant=#solid
                onPress={() => createAppPasswordControl->BadgeUi.openDialog}
                style={Style.Array([RescriptUi.flex1])}
              >
                <VerificationUi.ButtonIcon icon=SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded" />
                <BadgeUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Add App Password"}))}
                </BadgeUi.ButtonText>
              </SettingsUtilityUi.Button>
            </SettingsList.ItemComponent>
            <SettingsList.DividerComponent />
            <Bindings.Reanimated.LayoutConfig skipEntering=true skipExiting=true>
              {switch appPasswords {
              | Nullable.Value(passwords) if passwords->Array.length > 0 =>
                <Bindings.NativeView style={Style.Array([RescriptUi.overflowHidden])}>
                  {passwords
                  ->Array.map(appPassword =>
                    <Bindings.Reanimated.View
                      key=appPassword.name
                      style=RescriptUi.wFull
                      entering=Bindings.Reanimated.fadeIn
                      exiting=Bindings.Reanimated.fadeOut
                      layout={Bindings.Reanimated.linearTransition->Bindings.Reanimated.delay(150.)}
                    >
                      <SettingsList.ItemComponent>
                        <AppPasswordCard appPassword />
                      </SettingsList.ItemComponent>
                    </Bindings.Reanimated.View>
                  )
                  ->React.array}
                </Bindings.NativeView>
              | Nullable.Value(_) =>
                <SettingsUtilityUi.EmptyState
                  icon=SvgIconGrowth.\"Growth_Stroke2_Corner0_Rounded"
                  message={l(Lingui.msgTag`No app passwords yet`)}
                />
              | _ =>
                <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.flex1,
                    RescriptUi.justifyCenter,
                    RescriptUi.alignCenter,
                    SettingsUtilityUi.py4xl,
                  ])}
                >
                  <SettingsActivityUi.Loader size=#xl />
                </Bindings.NativeView>
              }}
            </Bindings.Reanimated.LayoutConfig>
          </SettingsList.ContainerComponent>}
    </SettingsScreenUi.Content>
    <AddAppPasswordDialog
      control=createAppPasswordControl
      passwords={switch appPasswords {
      | Nullable.Value(passwords) => passwords->Array.map(p => p.name)
      | _ => []
      }}
    />
  </SettingsScreenUi.Screen>
})
