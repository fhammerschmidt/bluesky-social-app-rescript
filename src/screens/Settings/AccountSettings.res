module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {key?: string}

let \"AccountSettingsScreen" = React.component((_props: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {currentAccount} = SettingsAccountUi.useSession()
  let {data: profile} = SettingsAccountUi.useProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
  })
  let emailDialogControl = SettingsAccountUi.useEmailDialogControl()
  let birthdayControl = BadgeUi.useDialogControl()
  let changeHandleControl = BadgeUi.useDialogControl()
  let changePasswordControl = BadgeUi.useDialogControl()
  let exportCarControl = BadgeUi.useDialogControl()
  let deactivateAccountControl = BadgeUi.useDialogControl()
  let deleteAccountControl = BadgeUi.useDialogControl()
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Account"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.ItemComponent>
          <SettingsList.ItemIconComponent
            icon=SvgIconEnvelope.\"Envelope_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent style={Style.Array([SettingsAccountUi.flex0])}>
            {Lingui.trans(Lingui.msg({message: "Email"}))}
          </SettingsList.ItemTextComponent>
          {switch currentAccount {
          | Nullable.Value(account) =>
            <>
              <SettingsList.BadgeTextComponent style={Style.Array([RescriptUi.flex1])}>
                {switch account.email {
                | Nullable.Value(email) if Bindings.JsValue.isTruthy(email) => React.string(email)
                | _ => Lingui.trans(Lingui.msg({message: "(no email)"}))
                }}
              </SettingsList.BadgeTextComponent>
              {Bindings.JsValue.isTruthy(account.emailConfirmed)
                ? React.jsx(
                    SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded",
                    dict{
                      "fill": Bindings.JsValue.toUnknown(t.palette.primary_500),
                      "size": Bindings.JsValue.toUnknown("md"),
                    },
                  )
                : React.null}
            </>
          | _ => React.null
          }}
        </SettingsList.ItemComponent>
        {switch currentAccount {
        | Nullable.Value(account) if !Bindings.JsValue.isTruthy(account.emailConfirmed) =>
          <SettingsList.PressableItemComponent
            label={l(Lingui.msgTag`Verify your email`)}
            onPress={() =>
              emailDialogControl->SettingsAccountUi.openEmail({id: SettingsAccountUi.verifyEmail})}
            style={Style.Array([
              SettingsAccountUi.myXs,
              SettingsAccountUi.mxLg,
              SettingsAccountUi.roundedMd,
              Style.Object(
                dict{"backgroundColor": Bindings.JsValue.toUnknown(t.palette.primary_50)},
              ),
            ])}
            hoverStyle={Style.Array([
              Style.Object(
                dict{"backgroundColor": Bindings.JsValue.toUnknown(t.palette.primary_100)},
              ),
            ])}
            contentContainerStyle={Style.Array([
              SettingsAccountUi.roundedMd,
              SettingsAccountUi.pxLg,
            ])}
          >
            <SettingsList.ItemIconComponent
              icon=SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded" color=t.palette.primary_500
            />
            <SettingsList.ItemTextComponent
              style={Style.Array([
                Style.Object(dict{"color": Bindings.JsValue.toUnknown(t.palette.primary_500)}),
                RescriptUi.fontSemiBold,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Verify your email"}))}
            </SettingsList.ItemTextComponent>
            <SettingsList.ChevronComponent color=t.palette.primary_500 />
          </SettingsList.PressableItemComponent>
        | _ => React.null
        }}
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Update email`)}
          onPress={() =>
            emailDialogControl->SettingsAccountUi.openEmail({id: SettingsAccountUi.updateEmail})}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconPencil.\"PencilLine_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Update email"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
        <SettingsList.DividerComponent />
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Password`)}
          onPress={() => BadgeUi.openDialog(changePasswordControl)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconLock.\"Lock_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Password"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Handle`)}
          onPress={() => BadgeUi.openDialog(changeHandleControl)}
          accessibilityHint={l(Lingui.msgTag`Opens change handle dialog`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconAt.\"At_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Handle"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
        <SettingsList.ItemComponent>
          <SettingsList.ItemIconComponent
            icon=SvgIconBirthdayCake.\"BirthdayCake_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Birthday"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.BadgeButtonComponent
            label={l(Lingui.msgTag`Edit`)} onPress={_ => BadgeUi.openDialog(birthdayControl)}
          />
        </SettingsList.ItemComponent>
        <SettingsAccountUi.AgeAssuranceAccountCard
          style={Style.Array([
            SettingsAccountUi.pxXl,
            SettingsAccountUi.ptXs,
            SettingsAccountUi.pbMd,
          ])}
        />
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/automation-label")}
          label={l(Lingui.msgTag`Automation label`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconBot.\"Bot_Stroke2_Corner0_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Automation label"}))}
          </SettingsList.ItemTextComponent>
          {switch profile {
          | Nullable.Value(profile) =>
            <SettingsList.BadgeTextComponent>
              {React.string(
                BotBadge.isBotAccount(profile) ? l(Lingui.msgTag`On`) : l(Lingui.msgTag`Off`),
              )}
            </SettingsList.BadgeTextComponent>
          | _ => React.null
          }}
        </SettingsList.LinkItemComponent>
        <SettingsList.DividerComponent />
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Export my data`)}
          onPress={() => BadgeUi.openDialog(exportCarControl)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconCar.\"Car_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Export my data"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Deactivate account`)}
          onPress={() => BadgeUi.openDialog(deactivateAccountControl)}
          destructive=true
        >
          <SettingsList.ItemIconComponent icon=SvgIconFreeze.\"Freeze_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Deactivate account"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Delete account`)}
          onPress={() => BadgeUi.openDialog(deleteAccountControl)}
          destructive=true
        >
          <SettingsList.ItemIconComponent icon=SvgIconTrash.\"Trash_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Delete account"}))}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
    <SettingsAccountUi.BirthDateSettingsDialog control=birthdayControl />
    <SettingsAccountUi.ChangeHandleDialog control=changeHandleControl />
    <SettingsAccountUi.ChangePasswordDialog control=changePasswordControl />
    <SettingsAccountUi.ExportCarDialog control=exportCarControl />
    <SettingsAccountUi.DeactivateAccountDialog control=deactivateAccountControl />
    <SettingsAccountUi.DeleteAccountDialog
      control=deleteAccountControl deactivateDialogControl=deactivateAccountControl
    />
  </SettingsScreenUi.Screen>
})
