module Style = NativeStyle
module Image = MediaImageTypes

type selection = Null.t<Image.pickerImage> => unknown

@module("#/components/Dialog/DialogSheetWrapper")
external useSheetWrapper: unit => promise<array<Image.pickerImage>> => promise<
  array<Image.pickerImage>,
> = "useSheetWrapper"

@module("#/lib/constants")
external sizeConfig: Image.compressionOptions = "IMAGE_SIZE_CONFIG_2K_1MB"

@module("react")
external useRawImageState: unit => (option<Image.composerImage>, Image.composerImage => unit) =
  "useState"

type libraryOptions = {
  onSelect: Nullable.t<selection>,
  requestPhotoAccessIfNeeded: unit => promise<bool>,
  sheetWrapper: promise<array<Image.pickerImage>> => promise<array<Image.pickerImage>>,
  setRawImage: Image.composerImage => unit,
  editImageDialogControl: BadgeUi.dialogControl,
}

// The original banner picker invokes openPicker without an argument.
@module("#/lib/media/picker")
external openPickerDefault: unit => promise<array<Image.pickerImage>> = "openPicker"

let logCropError = (message, reason) => {
  if !ManipNativeSave.isCancelledError(reason) {
    Logger.logger.error(LoggerTypes.Text(message), Some({"error": reason}))
  }
}

let openBannerLibrary = async (
  {
    onSelect,
    requestPhotoAccessIfNeeded,
    sheetWrapper,
    setRawImage,
    editImageDialogControl,
  }: libraryOptions,
) => {
  if await requestPhotoAccessIfNeeded() {
    let images = await sheetWrapper(openPickerDefault())
    switch images->Array.get(0) {
    | Some(image) =>
      await NativeControl.createAwaitGuard(
        async () => {
          if AppEnv.isNative {
            switch onSelect {
            | Nullable.Value(select) =>
              let cropped = await Picker.openCropper(
                dict{
                  "imageUri": JsValue.toUnknown(image.path),
                  "aspectRatio": JsValue.toUnknown(3.),
                },
              )
              select(Null.Value(await Manip.compressIfNeeded(cropped, sizeConfig)))->ignore
            | _ => ()
            }
          } else {
            let raw = await ComposerImageState.createComposerImage(Image.pickerInput(image))
            setRawImage(raw)
            DialogTypes.openControl(editImageDialogControl)
          }
        },
        () => (),
        reason => logCropError("Failed to crop banner", reason),
      )()
    | None => ()
    }
  }
}

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/alf") @scope(("tokens", "color")) external tempPurple: string = "temp_purple"

let openCamera = async (aspect, onSelect, requestPermission) => {
  if (await requestPermission())->Option.getOr(false) {
    switch await Picker.openCamera(dict{"aspect": JsValue.toUnknown(aspect)}) {
    | Some(image) if JsValue.isTruthy(image) =>
      switch onSelect {
      | Nullable.Value(select) =>
        select(
          Null.Value(await Manip.compressIfNeeded(image :> Image.pickerImage, sizeConfig)),
        )->ignore
      | _ => ()
      }
    | _ => ()
    }
  }
}

let changeEditImage = async (image, onSelect) => {
  let compressed = await Compress.compressImage(image, sizeConfig)
  switch onSelect {
  | Nullable.Value(select) => select(Null.Value(compressed))->ignore
  | _ => ()
  }
}

module MenuRoot = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module MenuOuter = {
  type props = {showCancel: bool, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module MenuItem = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => promise<unit>,
    children: React.element,
  }

  @module("#/components/Menu") external make: React.component<props> = "Item"
}

module MenuRemoveItem = {
  type props = {testID: string, label: string, onPress: unit => unit, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Item"
}

module EventStopper = {
  type props = {onKeyDown: bool, children: React.element}
  @module("#/view/com/util/EventStopper") external make: React.component<props> = "EventStopper"
}

// Specialization of the common editor's ignored-result onChange callback;
// preserve the actual async function return rather than wrap or discard it.
module EditImageDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    image: option<Image.composerImage>,
    onChange: Image.composerImage => promise<unit>,
    aspectRatio: float,
    circularCrop?: bool,
  }

  @module("#/view/com/composer/photos/EditImageDialog")
  external make: React.component<props> = "EditImageDialog"
}

type avatarLibraryOptions = {
  onSelect: selection,
  requestPhotoAccessIfNeeded: unit => promise<bool>,
  sheetWrapper: promise<array<Image.pickerImage>> => promise<array<Image.pickerImage>>,
  setRawImage: Image.composerImage => unit,
  editImageDialogControl: BadgeUi.dialogControl,
  circular: bool,
}

let openAvatarLibrary = async (
  {
    onSelect,
    requestPhotoAccessIfNeeded,
    sheetWrapper,
    setRawImage,
    editImageDialogControl,
    circular,
  }: avatarLibraryOptions,
) => {
  if await requestPhotoAccessIfNeeded() {
    let images = await sheetWrapper(
      Picker.openPicker(
        Nullable.make(
          dict{
            "aspect": JsValue.toUnknown([1, 1]),
          },
        ),
      ) :> promise<array<Image.pickerImage>>,
    )
    switch images->Array.get(0) {
    | Some(image) =>
      await NativeControl.createAwaitGuard(
        async () => {
          if AppEnv.isNative {
            let cropped = await Picker.openCropper(
              dict{
                "imageUri": JsValue.toUnknown(image.path),
                "shape": JsValue.toUnknown(circular ? "circle" : "rectangle"),
                "aspectRatio": JsValue.toUnknown(1.),
              },
            )
            onSelect(Null.Value(await Manip.compressIfNeeded(cropped, sizeConfig)))->ignore
          } else {
            let raw = await ComposerImageState.createComposerImage(Image.pickerInput(image))
            setRawImage(raw)
            DialogTypes.openControl(editImageDialogControl)
          }
        },
        () => (),
        reason => logCropError("Failed to crop avatar", reason),
      )()
    | None => ()
    }
  }
}

let openAvatarCamera = async (onSelect, requestPermission) => {
  if (await requestPermission())->Option.getOr(false) {
    switch await Picker.openCamera(dict{"aspect": JsValue.toUnknown([1, 1])}) {
    | Some(image) if JsValue.isTruthy(image) =>
      onSelect(
        Null.Value(await Manip.compressIfNeeded(image :> Image.pickerImage, sizeConfig)),
      )->ignore
    | _ => ()
    }
  }
}

let changeAvatarImage = async (image, onSelect) => {
  let compressed = await Compress.compressImage(image, sizeConfig)
  onSelect(Null.Value(compressed))->ignore
}
