module Style = NativeStyle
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

let styles = NativeApi.StyleSheet.create({
  editButtonContainer: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "width": JsValue.toUnknown(24),
      "height": JsValue.toUnknown(24),
      "bottom": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
      "borderRadius": JsValue.toUnknown(12),
      "alignItems": JsValue.toUnknown("center"),
      "justifyContent": JsValue.toUnknown("center"),
    },
  ),
})

let \"EditableUserAvatar" = ({?kind, size, avatar, onSelectNewAvatar}: editableProps) => {
  let kind = kind->Option.getOr(#user)
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {requestCameraAccessIfNeeded} = UsePermissions.useCameraPermission()
  let {requestPhotoAccessIfNeeded} = UsePermissions.usePhotoLibraryPermission()
  let (rawImage, setRawImage) = ProfileMediaUi.useRawImageState()
  let editImageDialogControl = BadgeUi.useDialogControl()
  let sheetWrapper = ProfileMediaUi.useSheetWrapper()
  let circular = kind != #algo && kind != #list
  let aviStyle = React.useMemo2(() => Style.Object(
    dict{
      "width": JsValue.toUnknown(size),
      "height": JsValue.toUnknown(size),
      "borderRadius": JsValue.toUnknown(circular ? Math.floor(size /. 2.) : size > 32. ? 8. : 3.),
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
            NativePressable.raw,
            dict{
              ...props,
              "testID": JsValue.toUnknown("changeAvatarBtn"),
              "children": JsValue.toUnknown(
                React.array([
                  {
                    switch avatar {
                    | Nullable.Value(uri) if JsValue.isTruthy(uri) =>
                      <ExpoImage.EditableAvatar
                        testID="userAvatarImage"
                        style=aviStyle
                        source={{uri: uri}}
                        accessibilityRole=#image
                      />
                    | _ => <AvatarReadOnly.Fallback kind shape=Nullable.undefined size />
                    }
                  },
                  <NativeView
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
                        "height": JsValue.toUnknown(14),
                        "width": JsValue.toUnknown(14),
                        "style": JsValue.toUnknown(t.atoms.text),
                      },
                    )}
                  </NativeView>,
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
        {JsValue.isTruthy(avatar)
          ? <>
              <ConvoUi.Divider />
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
  let name = switch profile->ProfileModeration.displayName {
  | Some(name) if JsValue.isTruthy(name) => name
  | _ => Handles.sanitizeHandle(profile->ProfileModeration.handle, None, None)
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
  let props = JsObject.omitOwnEnumerable(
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
  let queryClient = ReactQuery.useQueryClient()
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
        "subject": JsValue.toUnknown(profile->ProfileModeration.did),
        "from": JsValue.toUnknown("post"),
      },
    )
    liveControl->BadgeUi.openDialog
  }
  let avatarEl = React.jsx(
    AvatarPreviewUi.rawAvatar,
    dict{
      "avatar": JsValue.toUnknown(profile->ProfileModeration.avatar),
      "moderation": JsValue.toUnknown(moderation),
      "type": JsValue.toUnknown(PostUi.avatarKind(profile)),
      "live": JsValue.toUnknown(status->LiveStatusTypes.isActive ? Nullable.make(true) : live),
      ...props,
    },
  )
  let linkStyle = switch AvatarPreviewUi.kind(props) {
  | Nullable.Value(#algo | #list) =>
    Style.Object(dict{"borderRadius": JsValue.toUnknown(AvatarPreviewUi.size(props) > 32. ? 8 : 3)})
  | _ => RescriptUi.roundedFull
  }
  <AvatarPreviewUi.ProfileHoverCard did={profile->ProfileModeration.did} disable=disableHoverCard>
    {if JsValue.isTruthy(disableNavigation) {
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
      | _ if JsValue.isTruthy(disableLink) => avatarEl
      | _ =>
        <AvatarPreviewUi.Link
          label={l(Lingui.msgTag`${Lingui.Text(avatarLabel(profile))}'s avatar`)}
          accessibilityHint={l(Lingui.msgTag`Opens this profile`)}
          to={AvatarPreviewUi.makeProfileLink({
            did: profile->ProfileModeration.did,
            handle: profile->ProfileModeration.handle,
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
