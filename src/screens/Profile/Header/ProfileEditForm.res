module Style = NativeStyle

let cancelButton = (l, onPressCancel) =>
  <ProfileEditFormUi.Button
    label={l(Lingui.msgTag`Cancel`)}
    onPress=onPressCancel
    size=#small
    color=#primary
    variant=#ghost
    style={Style.Array([RescriptUi.roundedFull])}
    testID="editProfileCancelBtn"
  >
    <ProfileEditFormUi.ButtonText style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(Lingui.msgTag`Cancel`)}
    </ProfileEditFormUi.ButtonText>
  </ProfileEditFormUi.Button>

let saveButton = (
  l,
  theme: RescriptUi.theme,
  dirty,
  onPressSave,
  isSaving,
  displayNameTooLong,
  descriptionTooLong,
) =>
  <ProfileEditFormUi.SaveButton
    label={l(Lingui.msgTag`Save`)}
    onPress=onPressSave
    disabled={!dirty || isSaving || displayNameTooLong || descriptionTooLong}
    size=#small
    color=#primary
    variant=#ghost
    style={Style.Array([RescriptUi.roundedFull])}
    testID="editProfileSaveBtn"
  >
    <ProfileEditFormUi.ButtonText
      style={Style.Array([
        RescriptUi.textMd,
        dirty ? Style.False : Style.Object(theme.atoms->RescriptUi.textContrastLow),
      ])}
    >
      {Lingui.trans(Lingui.msgTag`Save`)}
    </ProfileEditFormUi.ButtonText>
    {isSaving ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon /> : React.null}
  </ProfileEditFormUi.SaveButton>

type props = {
  l: Lingui.descriptor => string,
  theme: RescriptUi.theme,
  isDraggingLinks: bool,
  cancelButton: unit => React.element,
  saveButton: unit => React.element,
  userBanner: Nullable.t<string>,
  onSelectNewBanner: Null.t<MediaImageTypes.imageMeta> => unit,
  userAvatar: Nullable.t<string>,
  onSelectNewAvatar: Null.t<MediaImageTypes.imageMeta> => unit,
  isUpdateProfileError: bool,
  updateProfileError: Nullable.t<unknown>,
  imageError: string,
  displayNameTooLong: bool,
  displayName: string,
  setDisplayName: string => unit,
  showVerificationWarning: bool,
  descriptionTooLong: bool,
  description: string,
  setDescription: string => unit,
  pronouns: string,
  pronounsControl: BadgeUi.dialogControl,
  setPronouns: string => unit,
  linksEnabled: bool,
  links: Nullable.t<array<ProfileLinkTypes.profileLink>>,
  did: string,
  setEditedLinks: array<ProfileLinkTypes.profileLink> => unit,
  onDragStateChange: bool => unit,
}

let nameWarning = \"MAX_DISPLAY_NAME" =>
  Lingui.trans(
    Lingui.msg({
      message: Lingui.pluralOtherText(
        \"MAX_DISPLAY_NAME",
        {other: "Name is too long. The maximum number of characters is #."},
      ),
    }),
  )

let bioWarning = \"MAX_DESCRIPTION" =>
  Lingui.trans(
    Lingui.msg({
      message: Lingui.pluralOtherText(
        \"MAX_DESCRIPTION",
        {other: "Bio is too long. The maximum number of characters is #."},
      ),
    }),
  )

let render = (p: props) => {
  let l = p.l
  let theme = p.theme
  let pronouns = p.pronouns
  let warningStyle = Style.Array([
    RescriptUi.textSm,
    RescriptUi.mtXs,
    RescriptUi.fontSemiBold,
    Style.Object(dict{"color": JsValue.toUnknown(theme.palette->RescriptUi.negative400)}),
  ])
  <ProfileEditFormUi.ScrollableInner
    label={l(Lingui.msgTag`Edit profile`)}
    scrollEnabled={!p.isDraggingLinks}
    style={Style.Array([RescriptUi.overflowHidden])}
    contentContainerStyle={Style.Array([RescriptUi.px0, RescriptUi.pt0])}
    header={<ProfileEditFormUi.Header renderLeft=p.cancelButton renderRight=p.saveButton>
      <DraftUi.HeaderText>{Lingui.trans(Lingui.msgTag`Edit profile`)}</DraftUi.HeaderText>
    </ProfileEditFormUi.Header>}
  >
    <NativeView style={Style.Array([RescriptUi.relative])}>
      <ProfileEditFormUi.UserBanner banner=p.userBanner onSelectNewBanner=p.onSelectNewBanner />
      <NativeView
        style={Style.Array([
          RescriptUi.absolute,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(80),
              "left": JsValue.toUnknown(20),
              "width": JsValue.toUnknown(84),
              "height": JsValue.toUnknown(84),
              "borderWidth": JsValue.toUnknown(2),
              "borderRadius": JsValue.toUnknown(42),
              "borderColor": JsValue.toUnknown(theme.atoms.bg->RescriptUi.backgroundColor),
            },
          ),
        ])}
      >
        <ProfileEditFormUi.EditableUserAvatar
          size=80. avatar=p.userAvatar onSelectNewAvatar=p.onSelectNewAvatar
        />
      </NativeView>
    </NativeView>
    {p.isUpdateProfileError
      ? <NativeView style={Style.Array([ProfileEditFormUi.mtXl])}>
          <ProfileEditFormUi.ErrorMessage
            message={ProfileListUi.cleanError(p.updateProfileError)}
          />
        </NativeView>
      : React.null}
    {p.imageError != ""
      ? <NativeView style={Style.Array([ProfileEditFormUi.mtXl])}>
          <ProfileEditFormUi.ErrorMessage message=p.imageError />
        </NativeView>
      : React.null}
    <NativeView style={Style.Array([ProfileEditFormUi.mt4xl, RescriptUi.pxXl, RescriptUi.gapXl])}>
      <NativeView>
        <ProfileLinkDialogUi.LabelText>
          {Lingui.trans(Lingui.msgTag`Name`)}
        </ProfileLinkDialogUi.LabelText>
        <ProfileEditFormUi.FieldRoot isInvalid=p.displayNameTooLong>
          <ProfileEditFormUi.Input
            value=p.displayName
            onChangeText=p.setDisplayName
            label={l(Lingui.msgTag`Name`)}
            placeholder={l(Lingui.msgTag`e.g. Alice Lastname`)}
            testID="editProfileDisplayNameInput"
          />
        </ProfileEditFormUi.FieldRoot>
        {p.displayNameTooLong
          ? <RescriptUi.Text style=warningStyle>
              {nameWarning(ProfileEditFormUi.maxDisplayName)}
            </RescriptUi.Text>
          : React.null}
      </NativeView>
      {p.showVerificationWarning
        ? <ProfileEditFormUi.Admonition kind=#error>
            {Lingui.transWithComponents(
              Lingui.msg({
                message: "You are verified. You will lose your verification status if you change your display name. <0>Learn more.</0>",
              }),
              dict{
                "0": <ProfileEditFormUi.InlineLinkText
                  label={l(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
                  to=VerificationUi.learnMoreUrl
                />,
              },
            )}
          </ProfileEditFormUi.Admonition>
        : React.null}
      <NativeView>
        <ProfileLinkDialogUi.LabelText>
          {Lingui.trans(Lingui.msgTag`Bio`)}
        </ProfileLinkDialogUi.LabelText>
        <ProfileEditFormUi.FieldRoot isInvalid=p.descriptionTooLong>
          <ProfileEditFormUi.Input
            value=p.description
            onChangeText=p.setDescription
            multiline=true
            label={l(Lingui.msgTag`Bio`)}
            placeholder={l(Lingui.msgTag`Tell us a bit about yourself`)}
            testID="editProfileDescriptionInput"
          />
        </ProfileEditFormUi.FieldRoot>
        {p.descriptionTooLong
          ? <RescriptUi.Text style=warningStyle>
              {bioWarning(ProfileEditFormUi.maxDescription)}
            </RescriptUi.Text>
          : React.null}
      </NativeView>
      <NativeView>
        <ProfileLinkDialogUi.LabelText>
          {Lingui.trans(Lingui.msgTag`Pronouns`)}
        </ProfileLinkDialogUi.LabelText>
        <NativeView style={Style.Array([RescriptUi.flexRow])}>
          <ProfileEditFormUi.Button
            testID="editProfilePronounsBtn"
            label={pronouns != ""
              ? l(Lingui.msgTag`Edit pronouns: ${Lingui.Text(pronouns)}`)
              : l(Lingui.msgTag`Add pronouns`)}
            size=#small
            color=#secondary
            variant={pronouns != "" ? #solid : #outline}
            onPress={() => p.pronounsControl->BadgeUi.openDialog}
            style={Style.Object(
              pronouns != ""
                ? dict{
                    "paddingVertical": JsValue.toUnknown(PillSize.pillVertical),
                    "paddingLeft": JsValue.toUnknown(PillSize.pillRightText),
                    "paddingRight": JsValue.toUnknown(PillSize.pillRightGrip),
                  }
                : dict{
                    "borderStyle": JsValue.toUnknown("dashed"),
                    "borderWidth": JsValue.toUnknown(PillSize.pillDashedBorder),
                    "borderColor": JsValue.toUnknown(theme.palette->RescriptUi.contrast600),
                    "paddingVertical": JsValue.toUnknown(
                      PillSize.pillVertical - PillSize.pillDashedBorder,
                    ),
                    "paddingLeft": JsValue.toUnknown(PillSize.pillLeft - PillSize.pillDashedBorder),
                    "paddingRight": JsValue.toUnknown(
                      PillSize.pillRightText - PillSize.pillDashedBorder,
                    ),
                  },
            )}
          >
            {pronouns != ""
              ? <>
                  <ProfileEditFormUi.ButtonText
                    emoji=true numberOfLines=1. style={Style.Object(theme.atoms.text)}
                  >
                    {React.string(pronouns)}
                  </ProfileEditFormUi.ButtonText>
                  {React.jsx(
                    SvgIconPencil.\"Pencil_Stroke2_Corner2_Rounded",
                    dict{
                      "width": JsValue.toUnknown(14),
                      "style": JsValue.toUnknown(
                        Style.Array([
                          Style.Object(dict{"marginLeft": JsValue.toUnknown(-2)}),
                          Style.Object(theme.atoms->RescriptUi.textContrastLow),
                        ]),
                      ),
                    },
                  )}
                </>
              : <>
                  <ProfileEditFormUi.ButtonIcon
                    icon={SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded"}
                  />
                  <ProfileEditFormUi.ButtonText
                    style={Style.Object(dict{"marginLeft": JsValue.toUnknown(-2)})}
                  >
                    {Lingui.trans(Lingui.msgTag`Add pronouns`)}
                  </ProfileEditFormUi.ButtonText>
                </>}
          </ProfileEditFormUi.Button>
        </NativeView>
        <PronounsDialog control=p.pronounsControl pronouns onSave=p.setPronouns />
      </NativeView>
      {switch p.links {
      | Nullable.Value(links) if p.linksEnabled =>
        <ProfileLinksEditor
          did=p.did links onChange=p.setEditedLinks onDragStateChange=p.onDragStateChange
        />
      | _ => React.null
      }}
    </NativeView>
  </ProfileEditFormUi.ScrollableInner>
}
