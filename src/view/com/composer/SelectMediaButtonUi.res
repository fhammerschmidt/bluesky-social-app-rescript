module Style = Bindings.NativeStyle
module Ui = RescriptUi
module File = Bindings.ExpoFileSystem

type assetType = [#video | #image | #gif]
// Native picker returns an open asset object, whose original fields and spread
// order (including browser File, unknown fields and symbols) are preserved.
type asset = dict<unknown>
@get external mimeType: asset => Nullable.t<string> = "mimeType"
@get external uri: asset => string = "uri"
@get external file: asset => Nullable.t<File.browserFile> = "file"
@get external requiredFile: asset => File.browserFile = "file"
@get external fileSize: asset => Nullable.t<float> = "fileSize"
@get external duration: asset => Nullable.t<float> = "duration"
@set external setDuration: (asset, float) => unit = "duration"
@send external slice: (array<asset>, float, float) => array<asset> = "slice"

@module("#/lib/media/util") external extractDataUriMime: string => string = "extractDataUriMime"

@module("#/lib/media/util")
external blobToDataUri: File.browserFile => promise<string> = "blobToDataUri"

@module("./videos/metadata") external hasWebCodecs: unit => bool = "hasWebCodecs"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/lib/constants") external videoMaxDuration: float = "VIDEO_MAX_DURATION_MS"
@module("#/lib/constants") external videoMaxSize: float = "VIDEO_MAX_SIZE"
@module("#/lib/constants") external videoMaxSizeMb: float = "VIDEO_MAX_SIZE_MB"

@module("#/view/com/composer/state/composer")
external maxGalleryImages: float = "MAX_GALLERY_IMAGES"

type pickerOptions = {selectionCountRemaining: float, videoMaxDurationMs: float}
type pickerResult = {canceled: bool, assets: array<asset>}

@module("#/lib/media/picker")
external openUnifiedPicker: pickerOptions => promise<pickerResult> = "openUnifiedPicker"

@module("#/components/Dialog/sheet-wrapper")
external useSheetWrapper: unit => promise<pickerResult> => promise<pickerResult> = "useSheetWrapper"

type photoPermission = {requestPhotoAccessIfNeeded: unit => promise<bool>}
type videoPermission = {requestVideoAccessIfNeeded: unit => promise<bool>}

@module("#/lib/hooks/usePermissions")
external usePhotoLibraryPermission: unit => photoPermission = "usePhotoLibraryPermission"

@module("#/lib/hooks/usePermissions")
external useVideoLibraryPermission: unit => videoPermission = "useVideoLibraryPermission"

type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"

@get external textContrastLow: Ui.themeAtoms => Style.t = "text_contrast_low"
@module("#/alf") @scope("atoms") external pSm: Style.t = "p_sm"

module Button = {
  type props = {
    testID: string,
    onPress: unit => promise<unit>,
    label: string,
    accessibilityHint: string,
    style: Style.t,
    variant: [#ghost],
    shape: [#round],
    color: [#primary],
    disabled: option<bool>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
