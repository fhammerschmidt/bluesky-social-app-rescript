module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  @as("type") kind?: [#labeler | #default],
  banner: Nullable.t<string>,
  moderation?: Nullable.t<Bindings.ProfileModeration.ui>,
  onSelectNewBanner?: Nullable.t<ProfileMediaUi.selection>,
}

type styles = {editButtonContainer: Style.t, bannerImage: Style.t, labelerBanner: Style.t}

let styles = Bindings.NativeApi.StyleSheet.create({
  editButtonContainer: Style.Object(
    dict{
      "position": Bindings.JsValue.toUnknown("absolute"),
      "width": Bindings.JsValue.toUnknown(24),
      "height": Bindings.JsValue.toUnknown(24),
      "bottom": Bindings.JsValue.toUnknown(8),
      "right": Bindings.JsValue.toUnknown(24),
      "borderRadius": Bindings.JsValue.toUnknown(12),
      "alignItems": Bindings.JsValue.toUnknown("center"),
      "justifyContent": Bindings.JsValue.toUnknown("center"),
    },
  ),
  bannerImage: Style.Object(
    dict{"width": Bindings.JsValue.toUnknown("100%"), "height": Bindings.JsValue.toUnknown(150)},
  ),
  labelerBanner: Style.Object(
    dict{"backgroundColor": Bindings.JsValue.toUnknown(ProfileMediaUi.tempPurple)},
  ),
})

let \"UserBanner" = React.component(({?kind, banner, ?moderation, ?onSelectNewBanner}: props) => {
  let moderation = moderation->Option.getOr(Nullable.undefined)
  let onSelectNewBanner = onSelectNewBanner->Option.getOr(Nullable.undefined)
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {requestCameraAccessIfNeeded} = ProfileMediaUi.useCameraPermission()
  let {requestPhotoAccessIfNeeded} = SelectMediaButtonUi.usePhotoLibraryPermission()
  let sheetWrapper = ProfileMediaUi.useSheetWrapper()
  let (rawImage, setRawImage) = ProfileMediaUi.useRawImageState()
  let editImageDialogControl = BadgeUi.useDialogControl()
  let onOpenCamera = React.useCallback2(
    () => ProfileMediaUi.openCamera([3, 1], onSelectNewBanner, requestCameraAccessIfNeeded),
    (onSelectNewBanner, requestCameraAccessIfNeeded),
  )
  let onOpenLibrary = React.useCallback4(() =>
    ProfileMediaUi.openBannerLibrary({
      onSelect: onSelectNewBanner,
      requestPhotoAccessIfNeeded,
      sheetWrapper,
      setRawImage,
      editImageDialogControl,
    })
  , (onSelectNewBanner, requestPhotoAccessIfNeeded, sheetWrapper, editImageDialogControl))
  let onRemoveBanner = React.useCallback1(() =>
    switch onSelectNewBanner {
    | Nullable.Value(select) => select(Null.null)->ignore
    | _ => ()
    }
  , [onSelectNewBanner])
  let onChangeEditImage = React.useCallback1(
    image => ProfileMediaUi.changeEditImage(image, onSelectNewBanner),
    [onSelectNewBanner],
  )
  switch onSelectNewBanner {
  | Nullable.Value(select) if Bindings.JsValue.isTruthy(select) =>
    <>
      <ProfileMediaUi.EventStopper onKeyDown=true>
        <ProfileMediaUi.MenuRoot>
          <ConvoUi.Trigger label={l(Lingui.msgTag`Edit avatar`)}>
            {({props}: DmEmojiUi.triggerChild) =>
              React.jsxs(
                Bindings.NativePressable.raw,
                dict{
                  ...props,
                  "testID": Bindings.JsValue.toUnknown("changeBannerBtn"),
                  "children": Bindings.JsValue.toUnknown(
                    React.array([
                      {
                        switch banner {
                        | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) =>
                          <Bindings.ExpoImage.ProfilePhoto
                            testID="userBannerImage"
                            style=styles.bannerImage
                            source={{uri: uri}}
                            accessible=true
                            accessibilityIgnoresInvertColors=true
                            useAppleWebpCodec=true
                          />
                        | _ =>
                          <Bindings.NativeView
                            testID="userBannerFallback"
                            style={Style.Array([
                              styles.bannerImage,
                              Style.Object(t.atoms.bg_contrast_25),
                            ])}
                          />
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
                    testID="changeBannerCameraBtn"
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
                testID="changeBannerLibraryBtn"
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
            {Bindings.JsValue.isTruthy(banner)
              ? <>
                  {React.jsx(ConvoUi.Divider.make, dict{})}
                  <ConvoUi.Group>
                    <ProfileMediaUi.MenuRemoveItem
                      testID="changeBannerRemoveBtn"
                      label={l(Lingui.msgTag`Remove Banner`)}
                      onPress=onRemoveBanner
                    >
                      <ConvoUi.ItemText>
                        {Lingui.trans(Lingui.msgTag`Remove Banner`)}
                      </ConvoUi.ItemText>
                      <ConvoUi.ItemIcon icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} />
                    </ProfileMediaUi.MenuRemoveItem>
                  </ConvoUi.Group>
                </>
              : React.null}
          </ProfileMediaUi.MenuOuter>
        </ProfileMediaUi.MenuRoot>
      </ProfileMediaUi.EventStopper>
      <ProfileMediaUi.EditImageDialog
        control=editImageDialogControl image=rawImage onChange=onChangeEditImage aspectRatio=3.
      />
    </>
  | _ =>
    let fallback = () =>
      <Bindings.NativeView
        style={Style.Array([
          styles.bannerImage,
          kind == Some(#labeler) ? styles.labelerBanner : Style.Object(t.atoms.bg_contrast_25),
        ])}
      />
    let isBlurred = () =>
      switch moderation {
      | Nullable.Value(moderation) => moderation->Bindings.ProfileModeration.blur
      | _ => false
      }
    switch banner {
    | Nullable.Value(uri)
      if Bindings.JsValue.isTruthy(uri) && !(isBlurred() && ProfileMediaUi.isAndroid) =>
      <Bindings.ExpoImage.ProfilePhoto
        style={Style.Array([styles.bannerImage, Style.Object(t.atoms.bg_contrast_25)])}
        contentFit=#cover
        source={{uri: uri}}
        blurRadius={isBlurred() ? 100. : 0.}
        accessible=true
        accessibilityIgnoresInvertColors=true
        useAppleWebpCodec=true
      />
    | _ => fallback()
    }
  }
})

let make = \"UserBanner"
