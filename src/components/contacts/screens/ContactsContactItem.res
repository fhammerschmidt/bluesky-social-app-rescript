module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {contact: ExpoContacts.contact, context: ContactDiscoveryUi.context}

let \"ContactItem" = React.component(({contact, context}: props) => {
  let gutter = ContactVerificationUi.useGutters((0., #wide))
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {currentAccount} = ListQueryContext.useSession()
  let name = ContactMatchDetails.name(contact)
  let phoneNumber = ContactMatchDetails.phoneNumber(contact)
  <NativeView
    style={Style.Array([
      gutter,
      RescriptUi.pyMd,
      RescriptUi.borderT,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <ProfileCardUi.Header>
      {switch ExpoContacts.image(contact) {
      | Nullable.Value(image) if JsValue.isTruthy(image) =>
        <ProfileCardUi.UserAvatar size=40. avatar={ExpoContacts.imageUri(image)} kind=#user />
      | _ =>
        <NativeView
          style={Style.Array([
            Style.Object(
              dict{
                "width": JsValue.toUnknown(40),
                "height": JsValue.toUnknown(40),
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
              Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.contrast0(t.palette))}),
            ])}
          >
            {switch name {
            | Nullable.Value(name) if name != "" =>
              React.string(name->String.charAt(0)->String.toLocaleUpperCase)
            | _ => ReactElements.undefined
            }}
          </RescriptUi.Text>
        </NativeView>
      }}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.textMd,
          RescriptUi.fontMedium,
          !JsValue.isTruthy(name)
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
        if phoneNumber != "" && JsValue.isTruthy(currentAccount) =>
        <FindContactsSettingsUi.Button
          label={l(Lingui.nullableTextMsgTag`Invite ${name} to join Bluesky`)}
          color=#secondary
          size=#small
          onPress={NativeControl.createAwaitChainGuard(
            _ =>
              PostUi.metric(
                ax,
                "contacts:matches:invite",
                dict{"entryPoint": JsValue.toUnknown(context)},
              ),
            _ =>
              ExpoSms.sendSMSAsync(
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
  </NativeView>
})

let make = \"ContactItem"
