module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

let updateLabels = (record: SettingsAutomationUi.profileRecord, wasAdded: ref<bool>) => {
  let labels = switch LexiconBindings.asMatch(
    LexiconBindings.selfLabels,
    record->Dict.get("labels"),
  ) {
  | Nullable.Value(labels) => labels
  | _ => {tag: "com.atproto.label.defs#selfLabels", values: []}
  }
  if labels.values->Array.some(label => label.val == "bot") {
    wasAdded := false
    labels->LexiconBindings.setLabelValues(labels.values->Array.filter(label => label.val != "bot"))
  } else {
    wasAdded := true
    labels.values->Array.push({val: "bot"})->ignore
  }
  if labels.values->Array.length == 0 {
    record->Dict.delete("labels")
  } else {
    record->Dict.set("labels", Bindings.JsValue.toUnknown(labels))
  }
  record
}

type props = {key?: string}

let \"AutomationLabelSettingsScreen" = React.component((_props: props) => {
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let {currentAccount} = SettingsAccountUi.useSession()
  let {data: profile} = SettingsAccountUi.useProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
  })
  let updateProfile = SettingsAutomationUi.useProfileUpdateMutation()
  let verification = VerificationState.useSimpleVerificationState({
    profile: ?(profile->Nullable.toOption),
  })
  let isBotLabeled =
    profile->Nullable.toOption->Option.map(BotBadge.isBotAccount)->Option.getOr(false)
  let canToggle = profile->Nullable.isNullable->not && !updateProfile.isPending
  let onToggle = () =>
    switch profile {
    | Nullable.Value(profile) =>
      let wasAdded = ref(false)
      ax->PostUi.metric(
        "bot:label:toggle",
        dict{"state": Bindings.JsValue.toUnknown(isBotLabeled ? "remove" : "add")},
      )
      updateProfile.mutate(
        {
          profile,
          updates: record => updateLabels(record, wasAdded),
          checkCommitted: fresh =>
            switch fresh {
            | Nullable.Value(fresh) =>
              let exists =
                fresh
                ->Profile.labels
                ->Nullable.toOption
                ->Option.map(labels => labels->Array.some(label => label.value == "bot"))
                ->Option.getOr(false)
              exists == wasAdded.contents
            | _ => false
            },
        },
        {
          onSuccess: () => {
            queryClient
            ->Bindings.ReactQuery.resetQueries({queryKey: [SettingsAutomationUi.feedKey]})
            ->ignore
            queryClient
            ->Bindings.ReactQuery.invalidateQueries({queryKey: [SettingsAutomationUi.threadKey]})
            ->ignore
          },
        },
      )
    | _ => ()
    }
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Automation Label"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <Bindings.NativeView
        style={Style.Array([SettingsAutomationUi.pXl, SettingsAutomationUi.gapXl])}
      >
        {switch profile {
        | Nullable.Value(profile) =>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.justifyCenter,
              RescriptUi.alignCenter,
              RescriptUi.gapSm,
              SettingsAutomationUi.roundedLg,
              RescriptUi.border,
              Style.Object(SettingsAutomationUi.bgContrast50(t.atoms)),
              Style.Object(t.atoms.border_contrast_low),
              Style.Object(
                dict{
                  "height": Bindings.JsValue.toUnknown(160),
                  "paddingRight": Bindings.JsValue.toUnknown(20),
                },
              ),
            ])}
          >
            <SettingsAutomationUi.UserAvatar
              size=42.
              avatar={Profile.avatar(profile)}
              kind={profile
              ->Profile.associated
              ->Option.map(associated => Bindings.JsValue.isTruthy(associated.labeler))
              ->Option.getOr(false)
                ? #labeler
                : #user}
            />
            <Bindings.NativeView>
              <Bindings.NativeView
                style={Style.Array([RescriptUi.flexRow, SettingsAutomationUi.alignBaseline])}
              >
                <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.flexRow,
                    RescriptUi.alignCenter,
                    RescriptUi.gapXs,
                  ])}
                >
                  <RescriptUi.Text
                    emoji=true
                    style={Style.Array([
                      SettingsAutomationUi.textXl,
                      RescriptUi.fontSemiBold,
                      RescriptUi.flexShrink,
                      RescriptUi.leadingTight,
                    ])}
                    numberOfLines=1.
                  >
                    {React.string(
                      switch Profile.displayName(profile) {
                      | Some(name) if Bindings.JsValue.isTruthy(name) => name
                      | _ => Profile.handle(profile)
                      },
                    )}
                  </RescriptUi.Text>
                  {verification.isVerified
                    ? React.jsx(
                        VerificationCheck.make,
                        dict{
                          "verifier": Bindings.JsValue.toUnknown(verification.role == #verifier),
                          "size": Bindings.JsValue.toUnknown("sm"),
                        },
                      )
                    : React.null}
                  <Bindings.NativeView
                    style={Style.Object(
                      dict{
                        "top": Bindings.JsValue.toUnknown(
                          SettingsAutomationUi.platformOffset({ios: -1.}),
                        ),
                      },
                    )}
                  >
                    <BotBadge profile alwaysShow=true width=17. />
                  </Bindings.NativeView>
                </Bindings.NativeView>
              </Bindings.NativeView>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textMd,
                  RescriptUi.leadingSnug,
                  Style.Object(t.atoms.text_contrast_medium),
                ])}
                numberOfLines=1.
              >
                {React.string("@")}
                {React.string(Profile.handle(profile))}
              </RescriptUi.Text>
            </Bindings.NativeView>
          </Bindings.NativeView>
        | _ => React.null
        }}
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          <RescriptUi.Text style={Style.Array([RescriptUi.text2xl, SettingsAutomationUi.fontBold])}>
            {Lingui.trans(Lingui.msg({message: "Add automation label to account"}))}
          </RescriptUi.Text>
          <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
            {Lingui.trans(
              Lingui.msg({
                message: "This label lets the world know that this account is automated. If turned on, this label appears next to the account's name on their profile and posts. It can be turned on or off at any time.",
              }),
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <SettingsScreenUi.Toggle.Item
          name="automation_label"
          disabled={!canToggle || updateProfile.isPending}
          value=isBotLabeled
          onChange={_ => onToggle()}
          label={l(Lingui.msgTag`Show automation label`)}
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.pMd,
            SettingsAutomationUi.roundedLg,
            RescriptUi.border,
            Style.Object(t.atoms.border_contrast_low),
            Style.Object(SettingsAutomationUi.bgContrast50(t.atoms)),
          ])}
        >
          <Bindings.NativeView style={Style.Array([SettingsAutomationUi.prXs])}>
            {React.jsx(
              SvgIconBot.\"Bot_Filled_Corner0_Rounded",
              dict{
                "width": Bindings.JsValue.toUnknown(24),
                "fill": Bindings.JsValue.toUnknown(t.atoms.text_contrast_medium->RescriptUi.color),
              },
            )}
          </Bindings.NativeView>
          <SettingsScreenUi.Toggle.LabelText
            style={Style.Array([RescriptUi.flex1, RescriptUi.textMd, RescriptUi.fontMedium])}
          >
            {Lingui.trans(Lingui.msg({message: "Show automation label"}))}
          </SettingsScreenUi.Toggle.LabelText>
          <SettingsScreenUi.Toggle.Platform />
        </SettingsScreenUi.Toggle.Item>
      </Bindings.NativeView>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
