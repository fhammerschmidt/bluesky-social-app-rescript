type props = {
  disabled?: bool,
  onAdd: array<MediaImageTypes.composerImage> => unit,
}

@react.componentWithProps
let make = ({?disabled, onAdd}: props) => {
  let translate = Lingui.useLingui().translate
  let {requestCameraAccessIfNeeded} = UsePermissions.useCameraPermission()
  let (permission, requestMediaPermission, _) = MediaLibrary.usePermissions(
    Some({granularPermissions: [#photo]}),
  )
  let theme = RescriptUi.useTheme()
  let mediaGranted =
    permission->Nullable.toOption->Option.map(ExpoMediaLibrary.granted)->Option.getOr(false)
  let mediaCanAskAgain =
    permission->Nullable.toOption->Option.map(ExpoMediaLibrary.canAskAgain)->Option.getOr(false)
  let onPressTakePicture = NativeControl.createAwaitGuard(
    async () => {
      if (await requestCameraAccessIfNeeded())->Option.getOr(false) {
        let canSave = if !mediaGranted && mediaCanAskAgain {
          (await requestMediaPermission()).granted
        } else {
          mediaGranted
        }
        switch await Picker.openCamera(dict{"aspect": JsValue.toUnknown([1, 1])}) {
        | Some(image) =>
          if AppEnv.isAndroid || canSave {
            await NativeControl.createAwaitGuard(
              path => ExpoMediaLibrary.createAsset(MediaLibrary.\"Asset", path),
              () => (),
              reason =>
                Logger.logger.warn(
                  "Failed to save camera image to media library",
                  Some({"safeMessage": reason}),
                ),
            )(image.path)
          }
          let input = MediaImageTypes.pickerInput(image)
          let result = await ComposerImageState.createComposerImage(input)
          onAdd([result])
        | None => ()
        }
      }
    },
    () => (),
    reason => Logger.logger.warn("Error using camera", Some({"error": reason})),
  )
  if AppEnv.isNative || AppEnv.isWebMobile {
    <Button.Async
      testID="openCameraButton"
      onPress=onPressTakePicture
      label={translate(Lingui.msgTag`Camera`)}
      accessibilityHint={translate(Lingui.msgTag`Opens camera on device`)}
      style={RescriptUi.pSm}
      variant=#ghost
      shape=#round
      color=#primary
      ?disabled
    >
      {React.jsx(
        SvgIconCamera.\"Camera_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("lg"),
          "style": JsValue.toUnknown(
            switch disabled {
            | Some(true) => NativeStyle.Object(theme.atoms.text_contrast_low)
            | Some(false) => NativeStyle.False
            | None => NativeStyle.Undefined
            },
          ),
        },
      )}
    </Button.Async>
  } else {
    React.null
  }
}

let \"OpenCameraBtn" = make
