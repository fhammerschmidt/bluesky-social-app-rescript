module U = SelectMediaButtonUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module File = Bindings.ExpoFileSystem
module Picker = Bindings.ExpoImagePicker
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

let \"MAX_GALLERY_IMAGES" = U.maxGalleryImages
let \"VIDEO_MAX_SIZE_MB" = U.videoMaxSizeMb

type assetType = U.assetType

type error = [
  | #Unsupported
  | #MixedTypes
  | #MaxImages
  | #MaxVideos
  | #VideoTooLong
  | #FileTooBig
  | #MaxGIFs
]

let supportedVideoMimes = ["video/mp4", "video/mpeg", "video/webm", "video/quicktime"]

// As in the original, choose HEIC support once for the current platform.
let supportedImageMimes = [
  "image/gif",
  "image/jpeg",
  "image/png",
  "image/svg+xml",
  "image/webp",
  "image/avif",
  ...U.isNative ? ["image/heic"] : [],
]

let supportsImage = mime => supportedImageMimes->Array.includes(mime)

let extensionToMimeType = dict{
  "mp4": "video/mp4",
  "mov": "video/quicktime",
  "webm": "video/webm",
  "webp": "image/webp",
  "gif": "image/gif",
  "jpg": "image/jpeg",
  "jpeg": "image/jpeg",
  "png": "image/png",
  "svg": "image/svg+xml",
  "heic": "image/heic",
}

type classified = {kind: assetType, mimeType: string}

let inferredMime = asset => {
  let maybeMime = MediaUtil.extractDataUriMime(asset->Picker.uri)
  if maybeMime->String.startsWith("image/") || maybeMime->String.startsWith("video/") {
    Some(maybeMime)
  } else if maybeMime->String.startsWith("file/") {
    let extension =
      asset
      ->Picker.uri
      ->String.split(".")
      ->Array.pop
      ->Option.map(String.toLowerCase)
      ->Option.getOr("")
    extensionToMimeType->Dict.get(extension)
  } else {
    None
  }
}

let classify = async asset => {
  let? Some(mimeType) = switch asset->Picker.mimeType {
  | Nullable.Value(mime) if mime != "" => Some(mime)
  | _ => inferredMime(asset)
  }
  let? Some(kind) = if mimeType == "image/gif" {
    let bytes = if U.isWeb {
      // Await even when the optional browser file is absent, as in JS optional chaining.
      await (
        switch asset->Picker.file {
        | Nullable.Value(file) => file->File.browserArrayBuffer
        | _ => Promise.resolve(Nullable.undefined)
        }
      )
    } else {
      let file = File.make(asset->Picker.uri)
      file->File.exists ? await file->File.arrayBuffer : Nullable.undefined
    }
    let animated = switch bytes {
    | Nullable.Value(bytes) => IsAnimatedGif.isAnimatedGif(bytes).isAnimated
    | _ => true
    }
    Some(animated ? #gif : #image)
  } else if mimeType->String.startsWith("video/") {
    Some(#video)
  } else if mimeType->String.startsWith("image/") {
    Some(#image)
  } else {
    None
  }
  Some({kind, mimeType})
}

type processingOptions = {
  selectionCountRemaining: float,
  allowedAssetTypes: option<assetType>,
  videoMaxDurationMs: float,
}

type processed = {kind: option<assetType>, assets: array<U.asset>, errors: Set.t<error>}

let processAssets = async (assets, options) => {
  let errors = Set.make()
  let selectableAssetType = ref(None)
  let supported = ref([])
  let index = ref(0)
  while index.contents < Array.length(assets) {
    let asset = assets->Array.getUnsafe(index.contents)
    index := index.contents + 1
    let classification = await classify(asset)
    switch classification {
    | None =>
      errors->Set.add(#Unsupported)
      continue
    | Some({kind, mimeType}) =>
      selectableAssetType :=
        switch options.allowedAssetTypes {
        | Some(kind) => Some(kind)
        | None => selectableAssetType.contents->Option.orElse(Some(kind))
        }
      if Some(kind) !== selectableAssetType.contents {
        errors->Set.add(#MixedTypes)
        continue
      }
      if kind == #video {
        if U.isWeb && !(supportedVideoMimes->Array.includes(mimeType)) {
          errors->Set.add(#Unsupported)
          continue
        }
        if (
          U.isWeb &&
          !U.hasWebCodecs() &&
          V.isTruthy(asset->Picker.fileSize) &&
          asset->Picker.fileSize->Nullable.toOption->Option.getOr(0.) > U.videoMaxSize
        ) {
          errors->Set.add(#FileTooBig)
          continue
        }
      }
      if kind == #image && !supportsImage(mimeType) {
        errors->Set.add(#Unsupported)
        continue
      }
      if (
        kind == #gif &&
        U.isWeb &&
        V.isTruthy(asset->Picker.fileSize) &&
        asset->Picker.fileSize->Nullable.toOption->Option.getOr(0.) > U.videoMaxSize
      ) {
        errors->Set.add(#FileTooBig)
        continue
      }
      let uri = asset->Picker.uri
      let uri = if U.isWeb && kind == #image && V.isTruthy(asset->Picker.file) {
        await MediaUtil.blobToDataUri(asset->Picker.requiredBlobFile)
      } else {
        uri
      }
      // Spread the raw asset, including unknown/symbol fields, in the same
      // order as the TS implementation. Original mimeType may overwrite inference.
      supported.contents
      ->Array.push(dict{"mimeType": V.toUnknown(mimeType), ...asset, "uri": V.toUnknown(uri)})
      ->ignore
    }
  }
  if Array.length(supported.contents) > 0 {
    switch selectableAssetType.contents {
    | Some(#image) =>
      if Int.toFloat(Array.length(supported.contents)) > options.selectionCountRemaining {
        errors->Set.add(#MaxImages)
        supported := supported.contents->Bindings.JsArray.slice(0., options.selectionCountRemaining)
      }
    | Some(#video) =>
      if Array.length(supported.contents) > 1 {
        errors->Set.add(#MaxVideos)
        supported := supported.contents->Array.slice(~start=0, ~end=1)
      }
      let video = supported.contents->Array.getUnsafe(0)
      switch video->Picker.duration {
      | Nullable.Value(duration) if V.isTruthy(duration) =>
        if U.isWeb {
          video->Picker.setDuration(duration *. 1000.)
        }
        if (
          video->Picker.duration->Nullable.toOption->Option.getOr(0.) > options.videoMaxDurationMs
        ) {
          errors->Set.add(#VideoTooLong)
          supported := []
        }
      | _ =>
        errors->Set.add(#Unsupported)
        supported := []
      }
    | Some(#gif) =>
      if Array.length(supported.contents) > 1 {
        errors->Set.add(#MaxGIFs)
        supported := supported.contents->Array.slice(~start=0, ~end=1)
      }
    | None => ()
    }
  }
  {kind: selectableAssetType.contents, assets: supported.contents, errors}
}

type selected = {@as("type") kind: option<assetType>, assets: array<U.asset>, errors: array<string>}

type props<'result> = {
  disabled?: bool,
  allowedAssetTypes: option<assetType>,
  selectedAssetsCount: float,
  onSelectAssets: selected => 'result,
  autoOpen?: bool,
}

let errorText = (l, error: error) => {
  // The original eagerly translates all entries before indexing the error code.
  let messages = dict{
    "Unsupported": l(
      Lingui.msg({message: "One or more of your selected files are not supported."}),
    ),
    "MixedTypes": l(Lingui.msg({message: "Selecting multiple media types is not supported."})),
    "MaxImages": l(
      Lingui.msg({
        message: Lingui.macroTemplate`You can select up to ${Lingui.Text(
          Lingui.pluralOtherText(\"MAX_GALLERY_IMAGES", {other: "# images"}),
        )} in total.`,
        comment: "Error message for maximum number of images that can be selected to add to a post.",
      }),
    ),
    "MaxVideos": l(Lingui.msg({message: "You can only select one video at a time."})),
    "VideoTooLong": l(Lingui.msg({message: "Videos must be 10 minutes or less."})),
    "MaxGIFs": l(Lingui.msg({message: "You can only select one GIF at a time."})),
    "FileTooBig": l(
      Lingui.msg({
        message: Lingui.macroTemplate`One or more of your selected files are too large. Maximum size is ${Lingui.Number(
          \"VIDEO_MAX_SIZE_MB",
        )} MB.`,
      }),
    ),
  }
  messages->Dict.get(error :> string)->Option.getOr("")
}

let \"SelectMediaButton" = (
  {?disabled, allowedAssetTypes, selectedAssetsCount, onSelectAssets, ?autoOpen}: props<'result>,
) => {
  let l = Lingui.useLingui().translate
  let {requestPhotoAccessIfNeeded} = U.usePhotoLibraryPermission()
  let {requestVideoAccessIfNeeded} = U.useVideoLibraryPermission()
  let sheetWrapper = U.useSheetWrapper()
  let t = Ui.useTheme()
  let hasAutoOpened = React.useRef(false)
  let selectionCountRemaining = U.maxGalleryImages -. selectedAssetsCount
  let processSelectedAssets = React.useCallback4(async rawAssets => {
    let result = await processAssets(
      rawAssets,
      {selectionCountRemaining, allowedAssetTypes, videoMaxDurationMs: U.videoMaxDuration},
    )
    let errors = result.errors->Set.toArray->Array.map(errorText(l, _))
    onSelectAssets({kind: result.kind, assets: result.assets, errors})->ignore
  }, (l, onSelectAssets, selectionCountRemaining, allowedAssetTypes))
  let onPressSelectMedia = React.useCallback6(async () => {
    let allowed = if U.isNative {
      let (photoAccess, videoAccess) = await Promise.all2((
        requestPhotoAccessIfNeeded(),
        requestVideoAccessIfNeeded(),
      ))
      photoAccess || videoAccess
    } else {
      true
    }
    if !allowed {
      U.toast(
        l(Lingui.msg({message: "You need to allow access to your media library."})),
        {kind: #error},
      )
    } else {
      if U.isNative && Bindings.NativeApi.Keyboard.isVisible() {
        Bindings.NativeApi.Keyboard.dismiss()
      }
      let result = await sheetWrapper(
        U.openUnifiedPicker({selectionCountRemaining, videoMaxDurationMs: U.videoMaxDuration}),
      )
      if !result.canceled {
        await processSelectedAssets(result.assets)
      }
    }
  }, (
    l,
    requestPhotoAccessIfNeeded,
    requestVideoAccessIfNeeded,
    sheetWrapper,
    processSelectedAssets,
    selectionCountRemaining,
  ))
  React.useEffect3(() => {
    if autoOpen->Option.getOr(false) && !hasAutoOpened.current && !(disabled->Option.getOr(false)) {
      hasAutoOpened.current = true
      onPressSelectMedia()->ignore
    }
    None
  }, (autoOpen, disabled, onPressSelectMedia))
  <U.Button
    testID="openMediaBtn"
    onPress=onPressSelectMedia
    label={l(
      Lingui.msg({
        message: "Add media to post",
        comment: "Accessibility label for button in composer to add images, a video, or a GIF to a post",
      }),
    )}
    accessibilityHint={l(
      Lingui.msg({
        message: Lingui.macroTemplate`Opens device gallery to select up to ${Lingui.Text(
          Lingui.pluralOtherText(\"MAX_GALLERY_IMAGES", {other: "# images"}),
        )}, or a single video or GIF.`,
        comment: "Accessibility hint for button in composer to add images, a video, or a GIF to a post.",
      }),
    )}
    style=U.pSm
    variant=#ghost
    shape=#round
    color=#primary
    disabled
  >
    {React.jsx(
      SvgIconImage.\"Image_Stroke2_Corner2_Rounded",
      dict{
        "size": V.toUnknown("lg"),
        "style": V.toUnknown(
          switch disabled {
          | Some(true) => t.atoms->U.textContrastLow
          | Some(false) => Style.False
          | None => Style.Undefined
          },
        ),
      },
    )}
  </U.Button>
}

let make = React.component(\"SelectMediaButton")
