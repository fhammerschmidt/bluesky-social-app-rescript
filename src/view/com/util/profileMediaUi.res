module Style = Bindings.NativeStyle
module Image = MediaImageTypes

type selection = Null.t<Image.pickerImage> => unknown
type cameraPermission = {requestCameraAccessIfNeeded: unit => promise<bool>}

@module("#/lib/hooks/usePermissions")
external useCameraPermission: unit => cameraPermission = "useCameraPermission"

@module("#/components/Dialog/sheet-wrapper")
external useSheetWrapper: unit => promise<array<Image.pickerImage>> => promise<
  array<Image.pickerImage>,
> = "useSheetWrapper"

@module("#/lib/constants")
external sizeConfig: Image.compressionOptions = "IMAGE_SIZE_CONFIG_2K_1MB"

@module("#/lib/media/picker")
external openCameraRaw: {"aspect": array<int>} => promise<Nullable.t<Image.pickerImage>> =
  "openCamera"

@module("#/lib/media/manip")
external compressIfNeeded: (
  Image.pickerImage,
  Image.compressionOptions,
) => promise<Image.pickerImage> = "compressIfNeeded"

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

@module("./profileMediaNativeActions")
external openBannerLibrary: libraryOptions => promise<unit> = "openBannerLibrary"

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/alf") @scope(("tokens", "color")) external tempPurple: string = "temp_purple"

let openCamera = async (aspect, onSelect, requestPermission) => {
  if await requestPermission() {
    switch await openCameraRaw({"aspect": aspect}) {
    | Nullable.Value(image) if Bindings.JsValue.isTruthy(image) =>
      switch onSelect {
      | Nullable.Value(select) =>
        select(Null.Value(await compressIfNeeded(image, sizeConfig)))->ignore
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

@module("./profileMediaNativeActions")
external openAvatarLibrary: avatarLibraryOptions => promise<unit> = "openAvatarLibrary"

let openAvatarCamera = async (onSelect, requestPermission) => {
  if await requestPermission() {
    switch await openCameraRaw({"aspect": [1, 1]}) {
    | Nullable.Value(image) if Bindings.JsValue.isTruthy(image) =>
      onSelect(Null.Value(await compressIfNeeded(image, sizeConfig)))->ignore
    | _ => ()
    }
  }
}

let changeAvatarImage = async (image, onSelect) => {
  let compressed = await Compress.compressImage(image, sizeConfig)
  onSelect(Null.Value(compressed))->ignore
}
