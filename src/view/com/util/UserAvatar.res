module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let \"DefaultAvatar" = AvatarReadOnly.\"DefaultAvatar"
let \"UserAvatar" = AvatarReadOnly.\"UserAvatar"
let make = \"UserAvatar"

type editableProps = {
  @as("type") kind?: AvatarReadOnly.kind,
  size: float,
  avatar: Nullable.t<string>,
  onSelectNewAvatar: ProfileMediaUi.selection,
}

type editStyles = {editButtonContainer: Style.t}

let styles = Bindings.NativeApi.StyleSheet.create({
  editButtonContainer: Style.Object(
    dict{
      "position": Bindings.JsValue.toUnknown("absolute"),
      "width": Bindings.JsValue.toUnknown(24),
      "height": Bindings.JsValue.toUnknown(24),
      "bottom": Bindings.JsValue.toUnknown(0),
      "right": Bindings.JsValue.toUnknown(0),
      "borderRadius": Bindings.JsValue.toUnknown(12),
      "alignItems": Bindings.JsValue.toUnknown("center"),
      "justifyContent": Bindings.JsValue.toUnknown("center"),
    },
  ),
})

let \"EditableUserAvatar" = ({?kind, size, avatar, onSelectNewAvatar}: editableProps) => {
  let kind = kind->Option.getOr(#user)
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {requestCameraAccessIfNeeded} = ProfileMediaUi.useCameraPermission()
  let {requestPhotoAccessIfNeeded} = SelectMediaButtonUi.usePhotoLibraryPermission()
  let (rawImage, setRawImage) = ProfileMediaUi.useRawImageState()
  let editImageDialogControl = BadgeUi.useDialogControl()
  let sheetWrapper = ProfileMediaUi.useSheetWrapper()
  let circular = kind != #algo && kind != #list
  let aviStyle = React.useMemo2(() => Style.Object(
    dict{
      "width": Bindings.JsValue.toUnknown(size),
      "height": Bindings.JsValue.toUnknown(size),
      "borderRadius": Bindings.JsValue.toUnknown(
        circular ? Math.floor(size /. 2.) : size > 32. ? 8. : 3.,
      ),
    },
  ), (circular, size))
  let onOpenCamera = React.useCallback2(
    () => ProfileMediaUi.openAvatarCamera(onSelectNewAvatar, requestCameraAccessIfNeeded),
    (onSelectNewAvatar, requestCameraAccessIfNeeded),
  )
  let onOpenLibrary = React.useCallback5(() =>
    ProfileMediaUi.openAvatarLibrary({
      onSelect: onSelectNewAvatar,
      requestPhotoAccessIfNeeded,
      sheetWrapper,
      setRawImage,
      editImageDialogControl,
      circular,
    })
  , (onSelectNewAvatar, requestPhotoAccessIfNeeded, sheetWrapper, editImageDialogControl, circular))
  let onRemoveAvatar = React.useCallback1(
    () => onSelectNewAvatar(Null.null)->ignore,
    [onSelectNewAvatar],
  )
  let onChangeEditImage = React.useCallback1(
    image => ProfileMediaUi.changeAvatarImage(image, onSelectNewAvatar),
    [onSelectNewAvatar],
  )
  <>
    <ProfileMediaUi.MenuRoot>
      <ConvoUi.Trigger label={l(Lingui.msgTag`Edit avatar`)}>
        {({props}: DmEmojiUi.triggerChild) =>
          React.jsxs(
            Bindings.NativePressable.raw,
            dict{
              ...props,
              "testID": Bindings.JsValue.toUnknown("changeAvatarBtn"),
              "children": Bindings.JsValue.toUnknown(
                React.array([
                  {
                    switch avatar {
                    | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) =>
                      <Bindings.ExpoImage.EditableAvatar
                        testID="userAvatarImage"
                        style=aviStyle
                        source={{uri: uri}}
                        accessibilityRole=#image
                      />
                    | _ => <AvatarReadOnly.Fallback kind shape=Nullable.undefined size />
                    }
                  },
                  <Bindings.NativeView
                    style={Style.Array([
                      styles.editButtonContainer,
                      Style.Object(t.atoms.bg_contrast_25),
                      RescriptUi.border,
                      Style.Object(t.atoms.border_contrast_low),
                    ])}
                  >
                    {React.jsx(
                      SvgIconCamera.\"Camera_Filled_Stroke2_Corner0_Rounded",
                      dict{
                        "height": Bindings.JsValue.toUnknown(14),
                        "width": Bindings.JsValue.toUnknown(14),
                        "style": Bindings.JsValue.toUnknown(t.atoms.text),
                      },
                    )}
                  </Bindings.NativeView>,
                ]),
              ),
            },
          )}
      </ConvoUi.Trigger>
      <ProfileMediaUi.MenuOuter showCancel=true>
        <ConvoUi.Group>
          {ProfileFollowListUi.isNative
            ? <ProfileMediaUi.MenuItem
                testID="changeAvatarCameraBtn"
                label={l(Lingui.msgTag`Upload from Camera`)}
                onPress=onOpenCamera
              >
                <ConvoUi.ItemText>
                  {Lingui.trans(Lingui.msgTag`Upload from Camera`)}
                </ConvoUi.ItemText>
                <ConvoUi.ItemIcon icon={SvgIconCamera.\"Camera_Stroke2_Corner0_Rounded"} />
              </ProfileMediaUi.MenuItem>
            : React.null}
          <ProfileMediaUi.MenuItem
            testID="changeAvatarLibraryBtn"
            label={l(Lingui.msgTag`Upload from Library`)}
            onPress=onOpenLibrary
          >
            <ConvoUi.ItemText>
              {ProfileFollowListUi.isNative
                ? Lingui.trans(Lingui.msgTag`Upload from Library`)
                : Lingui.trans(Lingui.msgTag`Upload from Files`)}
            </ConvoUi.ItemText>
            <ConvoUi.ItemIcon
              icon={SvgIconStreamingLive.\"StreamingLive_Stroke2_Corner0_Rounded"}
            />
          </ProfileMediaUi.MenuItem>
        </ConvoUi.Group>
        {Bindings.JsValue.isTruthy(avatar)
          ? <>
              {React.jsx(ConvoUi.Divider.make, dict{})}
              <ConvoUi.Group>
                <ProfileMediaUi.MenuRemoveItem
                  testID="changeAvatarRemoveBtn"
                  label={l(Lingui.msgTag`Remove Avatar`)}
                  onPress=onRemoveAvatar
                >
                  <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Remove Avatar`)}</ConvoUi.ItemText>
                  <ConvoUi.ItemIcon icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} />
                </ProfileMediaUi.MenuRemoveItem>
              </ConvoUi.Group>
            </>
          : React.null}
      </ProfileMediaUi.MenuOuter>
    </ProfileMediaUi.MenuRoot>
    <ProfileMediaUi.EditImageDialog
      control=editImageDialogControl
      image=rawImage
      onChange=onChangeEditImage
      aspectRatio=1.
      circularCrop=circular
    />
  </>
}

let \"EditableUserAvatar" = React.memo(React.component(\"EditableUserAvatar"))

let avatarLabel = profile => {
  let name = switch profile->Bindings.ProfileModeration.displayName {
  | Some(name) if Bindings.JsValue.isTruthy(name) => name
  | _ => Handles.sanitizeHandle(profile->Bindings.ProfileModeration.handle, None, None)
  }
  DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
}

let \"PreviewableUserAvatar" = (raw: dict<unknown>) => {
  let moderation = AvatarPreviewUi.moderation(raw)
  let profile = AvatarPreviewUi.profile(raw)
  let disableHoverCard = AvatarPreviewUi.disableHoverCard(raw)
  let disableNavigation = AvatarPreviewUi.disableNavigation(raw)
  let disableLink = AvatarPreviewUi.disableLink(raw)
  let onBeforePress = AvatarPreviewUi.onBeforePress(raw)
  let live = AvatarPreviewUi.live(raw)
  let props = Bindings.JsObject.omitOwnEnumerable(
    raw,
    [
      "moderation",
      "profile",
      "disableHoverCard",
      "disableNavigation",
      "disableLink",
      "onBeforePress",
      "live",
    ],
  )
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let status = LiveNowState.useActorStatus(Nullable.make(profile))
  let liveControl = BadgeUi.useDialogControl()
  let haptics = ProfileHeaderShellUi.useHaptics()
  let onPress = React.useCallback3(() => {
    switch onBeforePress {
    | Nullable.Value(callback) => callback()->ignore
    | _ => ()
    }
    AvatarPreviewUi.unstableCacheProfileView(queryClient, profile)->ignore
  }, (profile, queryClient, onBeforePress))
  let onOpenLiveStatus = () => {
    haptics.tap()
    PostUi.metric(
      ax,
      "live:card:open",
      dict{
        "subject": Bindings.JsValue.toUnknown(profile->Bindings.ProfileModeration.did),
        "from": Bindings.JsValue.toUnknown("post"),
      },
    )
    liveControl->BadgeUi.openDialog
  }
  let avatarEl = React.jsx(
    AvatarPreviewUi.rawAvatar,
    dict{
      "avatar": Bindings.JsValue.toUnknown(profile->Bindings.ProfileModeration.avatar),
      "moderation": Bindings.JsValue.toUnknown(moderation),
      "type": Bindings.JsValue.toUnknown(PostUi.avatarKind(profile)),
      "live": Bindings.JsValue.toUnknown(
        status->LiveStatusTypes.isActive ? Nullable.make(true) : live,
      ),
      ...props,
    },
  )
  let linkStyle = switch AvatarPreviewUi.kind(props) {
  | Nullable.Value(#algo | #list) =>
    Style.Object(
      dict{"borderRadius": Bindings.JsValue.toUnknown(AvatarPreviewUi.size(props) > 32. ? 8 : 3)},
    )
  | _ => RescriptUi.roundedFull
  }
  <AvatarPreviewUi.ProfileHoverCard
    did={profile->Bindings.ProfileModeration.did} disable=disableHoverCard
  >
    {if Bindings.JsValue.isTruthy(disableNavigation) {
      avatarEl
    } else {
      switch status->LiveStatusTypes.asActive {
      | Some(active) if ProfileFollowListUi.isNative || AvatarPreviewUi.isWebTouchDevice =>
        <>
          <AvatarPreviewUi.Button
            label={l(Lingui.msgTag`${Lingui.Text(avatarLabel(profile))}'s avatar`)}
            accessibilityHint={l(Lingui.msgTag`Opens live status dialog`)}
            onPress=onOpenLiveStatus
          >
            {avatarEl}
          </AvatarPreviewUi.Button>
          <LiveStatusDialog
            control=liveControl profile status embed={active->LiveStatusTypes.activeEmbed}
          />
        </>
      | _ if Bindings.JsValue.isTruthy(disableLink) => avatarEl
      | _ =>
        <AvatarPreviewUi.Link
          label={l(Lingui.msgTag`${Lingui.Text(avatarLabel(profile))}'s avatar`)}
          accessibilityHint={l(Lingui.msgTag`Opens this profile`)}
          to={AvatarPreviewUi.makeProfileLink({
            did: profile->Bindings.ProfileModeration.did,
            handle: profile->Bindings.ProfileModeration.handle,
          })}
          onPress
          style=linkStyle
        >
          {avatarEl}
        </AvatarPreviewUi.Link>
      }
    }}
  </AvatarPreviewUi.ProfileHoverCard>
}

let \"PreviewableUserAvatar" = React.memo(React.component(\"PreviewableUserAvatar"))
