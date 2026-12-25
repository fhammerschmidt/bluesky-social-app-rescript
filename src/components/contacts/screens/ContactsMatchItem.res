module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {
  profile: ProfileModeration.view,
  contact?: ExpoContacts.contact,
  moderationOpts: Nullable.t<ProfileModeration.options>,
  onRemoveSuggestion: string => unit,
  onFollow: unit => unit,
}

let \"MatchItem" = React.component((
  {profile, ?contact, moderationOpts, onRemoveSuggestion, onFollow}: props,
) => {
  let gutter = ContactVerificationUi.useGutters((0., #wide))
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let shadow = ProfileCardUi.useProfileShadow(profile)
  let contactName = React.useMemo2(() =>
    switch contact {
    | Some(contact) if JsValue.isTruthy(contact) =>
      let name = ContactMatchDetails.name(contact)
      if JsValue.isTruthy(name) {
        Nullable.make(l(Lingui.nullableTextMsgTag`Your contact ${name}`))
      } else {
        switch ContactMatchDetails.phoneNumber(contact) {
        | Some(number) if number != "" => Nullable.make(number)
        | _ => Nullable.null
        }
      }
    | _ => Nullable.null
    }
  , (contact, l))
  switch moderationOpts {
  | Nullable.Value(moderationOpts) if JsValue.isTruthy(moderationOpts) =>
    <NativeView
      style={Style.Array([
        gutter,
        RescriptUi.pyMd,
        RescriptUi.borderT,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <ProfileCardUi.Header>
        <ProfileCardUi.Avatar profile moderationOpts size=48. />
        <NativeView style={Style.Array([RescriptUi.flex1])}>
          <ProfileCardUi.Name
            profile moderationOpts textStyle={Style.Array([RescriptUi.leadingTight])}
          />
          <ProfileCardUi.Handle
            profile
            textStyle={Style.Array([
              JsValue.isTruthy(contactName) ? RescriptUi.textXs : Style.Null,
            ])}
          />
          {switch contactName {
          | Nullable.Value(name) if name != "" =>
            <RescriptUi.Text
              emoji=true
              style={Style.Array([
                RescriptUi.leadingSnug,
                Style.Object(t.atoms.text_contrast_medium),
                RescriptUi.textXs,
              ])}
              numberOfLines=1.
            >
              {React.string(name)}
            </RescriptUi.Text>
          | _ => React.null
          }}
        </NativeView>
        <FindContactsSettingsUi.FollowButton
          profile moderationOpts logContext=#FindContacts onFollow
        />
        {switch ProfileModeration.viewer(shadow) {
        | Nullable.Value({following}) if JsValue.isTruthy(following) => ReactElements.falseNode
        | _ =>
          <FindContactsSettingsUi.Button
            color=#secondary
            variant=#ghost
            label={l(Lingui.msgTag`Remove suggestion`)}
            onPress={() => onRemoveSuggestion(ProfileModeration.did(profile))}
            hoverStyle={Style.Array([
              RescriptUi.bgTransparent,
              Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}),
            ])}
            hitSlop={FindContactsSettingsUi.Button.Pixels(8.)}
          >
            <BadgeUi.SizedButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
          </FindContactsSettingsUi.Button>
        }}
      </ProfileCardUi.Header>
    </NativeView>
  | _ => React.null
  }
})

let make = \"MatchItem"
