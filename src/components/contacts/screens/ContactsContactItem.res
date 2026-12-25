module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {contact: Bindings.ExpoContacts.contact, context: ContactDiscoveryUi.context}

let \"ContactItem" = React.component(({contact, context}: props) => {
  let gutter = ContactVerificationUi.useGutters((0., #wide))
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {currentAccount} = ListQueryContext.useSession()
  let name = ContactMatchDetails.name(contact)
  let phoneNumber = ContactMatchDetails.phoneNumber(contact)
  <Bindings.NativeView
    style={Style.Array([
      gutter,
      RescriptUi.pyMd,
      RescriptUi.borderT,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <ProfileCardUi.Header>
      {switch Bindings.ExpoContacts.image(contact) {
      | Nullable.Value(image) if Bindings.JsValue.isTruthy(image) =>
        <ProfileCardUi.UserAvatar
          size=40. avatar={Bindings.ExpoContacts.imageUri(image)} kind=#user
        />
      | _ =>
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(40),
                "height": Bindings.JsValue.toUnknown(40),
              },
            ),
            RescriptUi.roundedFull,
            RescriptUi.justifyCenter,
            RescriptUi.alignCenter,
            Style.Object(RescriptUi.bgContrast400(t.atoms)),
          ])}
        >
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textLg,
              RescriptUi.fontSemiBold,
              Style.Object(
                dict{"color": Bindings.JsValue.toUnknown(RescriptUi.contrast0(t.palette))},
              ),
            ])}
          >
            {switch name {
            | Nullable.Value(name) if name != "" =>
              React.string(name->String.charAt(0)->String.toLocaleUpperCase)
            | _ => Bindings.ReactElements.undefined
            }}
          </RescriptUi.Text>
        </Bindings.NativeView>
      }}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.textMd,
          RescriptUi.fontMedium,
          !Bindings.JsValue.isTruthy(name)
            ? Style.Array([Style.Object(t.atoms.text_contrast_medium), RescriptUi.italic])
            : Style.False,
        ])}
        numberOfLines=2.
      >
        {switch name {
        | Nullable.Value(name) => React.string(name)
        | _ => Lingui.trans(Lingui.msgTag`No name`)
        }}
      </RescriptUi.Text>
      {switch (phoneNumber, currentAccount) {
      | (Some(phoneNumber), Nullable.Value(currentAccount))
        if phoneNumber != "" && Bindings.JsValue.isTruthy(currentAccount) =>
        <FindContactsSettingsUi.Button
          label={l(Lingui.nullableTextMsgTag`Invite ${name} to join Bluesky`)}
          color=#secondary
          size=#small
          onPress={Bindings.NativeControl.createAwaitChainGuard(
            _ =>
              PostUi.metric(
                ax,
                "contacts:matches:invite",
                dict{"entryPoint": Bindings.JsValue.toUnknown(context)},
              ),
            _ =>
              Bindings.ExpoSms.sendSMSAsync(
                [phoneNumber],
                l(
                  Lingui.msgTag`I'm on Bluesky as ${Lingui.Text(
                    ListQueryContext.accountHandle(currentAccount),
                  )} - come find me! https://bsky.app/download`,
                ),
              ),
            (_, _) => None,
            () => (),
            reason => {
              ProfileListMenuUi.showErrorToast(
                l(Lingui.msgTag`Failed to launch SMS app`),
                {kind: #error},
              )
              AccountSecurityUi.logError("Could not launch SMS", {safeMessage: reason})
            },
          )}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Invite`)}</BadgeUi.ButtonText>
        </FindContactsSettingsUi.Button>
      | _ => React.null
      }}
    </ProfileCardUi.Header>
  </Bindings.NativeView>
})

let make = \"ContactItem"
