module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Asset = Bindings.ExpoImagePicker
module Keyboard = Bindings.NativeApi.Keyboard

type imageUri = {uri: string, width: float, height: float, altText?: string}
type mediaOptions = {imageUris?: array<imageUri>, openGallery?: bool}
type shortcut = [#camera | #gallery]
type props = {onOpenComposer: mediaOptions => unit, onShortcutPress?: shortcut => unit}

@get @return(nullable)
external shortcutHandler: props => option<shortcut => unit> = "onShortcutPress"

@module("#/env") external isNative: bool = "IS_NATIVE"

type logger
@get external logger: PostUi.analytics => logger = "logger"
type logDetails = {error: Bindings.JsPromise.reason}
@send external logError: (logger, string, logDetails) => unit = "error"

// The picker accepts a missing duration; construct the original one-field object.
@obj
external galleryOptions: (~selectionCountRemaining: float, unit) => PickerShared.unifiedOptions = ""

module ShortcutButton = {
  type props = {
    onPress: Bindings.NativeEvents.propagationEvent => unit,
    label: string,
    accessibilityHint: string,
    variant: [#ghost],
    shape: [#round],
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let logFailure = (analytics, message, reason) => {
  if !String.includes(String.toLowerCase(Bindings.JsPromise.stringify(reason)), "cancel") {
    logError(logger(analytics), message, {error: reason})
  }
}

let dismissKeyboard = () =>
  if Keyboard.isVisible() {
    Keyboard.dismiss()
  }

let galleryImages = result => {
  let assets = Asset.requiredAssets(result)
  let canceled = Asset.canceled(result)
  if canceled || assets->Array.length == 0 {
    []
  } else {
    assets
    ->Array.filter(asset =>
      switch Asset.mimeType(asset) {
      | Nullable.Value(mimeType) => String.startsWith(mimeType, "image/")
      | _ => false
      }
    )
    ->Bindings.JsArray.slice(0., SelectMediaButtonUi.maxGalleryImages)
    ->Array.map(asset => {
      uri: Asset.uri(asset),
      width: Asset.width(asset),
      height: Asset.height(asset),
    })
  }
}

// Preserve the original gallery action on theme-only updates; keep the
// explicit memo local so lowering doesn't disable component optimization.
let useGalleryAction =
  @directive("'use no memo'") (
    analytics,
    onOpenComposer,
    onShortcutPress,
    requestPhotoAccessIfNeeded,
    requestVideoAccessIfNeeded,
    sheetWrapper,
  ) => React.useMemo6(() => {
      let run = Bindings.NativeControl.createConditionalAwaitChainGuard(
        () => {
          onShortcutPress->Option.forEach(callback => callback(#gallery))
          if isNative {
            true
          } else {
            onOpenComposer({openGallery: true})
            false
          }
        },
        () => Promise.all2((requestPhotoAccessIfNeeded(), requestVideoAccessIfNeeded())),
        (_, (photoAccess, videoAccess)) => {
          if !photoAccess && !videoAccess {
            None
          } else {
            dismissKeyboard()
            Some({
              pending: sheetWrapper(
                Picker.openUnifiedPicker(
                  galleryOptions(~selectionCountRemaining=SelectMediaButtonUi.maxGalleryImages, ()),
                ),
              ),
              finish: result => {
                let imageUris = galleryImages(result)
                if imageUris->Array.length > 0 {
                  onOpenComposer({imageUris: imageUris})
                }
              },
            })
          }
        },
        () => (),
        reason => logFailure(analytics, "Error opening image picker", reason),
      )
      event => {
        Bindings.NativeEvents.stopPropagation(event)
        run()->ignore
      }
    }, (
      analytics,
      onOpenComposer,
      onShortcutPress,
      requestPhotoAccessIfNeeded,
      requestVideoAccessIfNeeded,
      sheetWrapper,
    ))

let \"ComposerPromptMediaActions" = React.component((props: props) => {
  let onOpenComposer = props.onOpenComposer
  let onShortcutPress = shortcutHandler(props)
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let {requestCameraAccessIfNeeded} = UsePermissions.useCameraPermission()
  let {requestPhotoAccessIfNeeded} = UsePermissions.usePhotoLibraryPermission()
  let {requestVideoAccessIfNeeded} = UsePermissions.useVideoLibraryPermission()
  let sheetWrapper = SelectMediaButtonUi.useSheetWrapper()
  let onPressImage = useGalleryAction(
    analytics,
    onOpenComposer,
    onShortcutPress,
    requestPhotoAccessIfNeeded,
    requestVideoAccessIfNeeded,
    sheetWrapper,
  )
  let onPressCamera = Bindings.NativeControl.createConditionalAwaitChainGuard(
    () => {
      onShortcutPress->Option.forEach(callback => callback(#camera))
      true
    },
    requestCameraAccessIfNeeded,
    (_, access) =>
      if Bindings.JsValue.isTruthy(access) {
        dismissKeyboard()
        Some({
          pending: Picker.openCamera(dict{"mediaTypes": Bindings.JsValue.toUnknown("images")}),
          finish: image =>
            switch image {
            | Some(image) if Bindings.JsValue.isTruthy(image) =>
              onOpenComposer({
                imageUris: [{uri: image.path, width: image.width, height: image.height}],
              })
            | _ => ()
            },
        })
      } else {
        None
      },
    () => (),
    reason => logFailure(analytics, "Error opening camera", reason),
  )
  let icon = (component, interaction: RescriptUi.interaction) =>
    React.jsx(
      component,
      dict{
        "size": Bindings.JsValue.toUnknown("lg"),
        "style": Bindings.JsValue.toUnknown(
          dict{
            "color": Bindings.JsValue.toUnknown(
              interaction.hovered || interaction.pressed || interaction.focused
                ? theme.palette.primary_500
                : theme.palette->RescriptUi.contrast300,
            ),
          },
        ),
      },
    )
  <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapMd])}>
    {isNative
      ? <ShortcutButton
          onPress={event => {
            Bindings.NativeEvents.stopPropagation(event)
            onPressCamera()->ignore
          }}
          label={translate(Lingui.msgTag`Open camera`)}
          accessibilityHint={translate(Lingui.msgTag`Opens device camera`)}
          variant=#ghost
          shape=#round
        >
          {interaction => icon(SvgIconCamera.\"Camera_Stroke2_Corner0_Rounded", interaction)}
        </ShortcutButton>
      : Bindings.ReactElements.falseNode}
    <ShortcutButton
      onPress=onPressImage
      label={translate(Lingui.msgTag`Add image`)}
      accessibilityHint={translate(Lingui.msgTag`Opens image picker`)}
      variant=#ghost
      shape=#round
    >
      {interaction => icon(SvgIconImage.\"Image_Stroke2_Corner2_Rounded", interaction)}
    </ShortcutButton>
  </Bindings.NativeView>
})

let make = \"ComposerPromptMediaActions"
