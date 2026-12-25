module Lingui = Bindings.Lingui
module Avatar = OnboardingAvatarUi
module Catalog = OnboardingAvatarTypes
module Image = MediaImageTypes
module PickerApi = Bindings.ExpoImagePicker
module Manipulator = Bindings.ExpoImageManipulator

let useAvatar = Avatar.useAvatar

// Original hook returns a parametric Promise-preserving function; instantiate
// that same function at both native picker result types without wrapping it.
module SheetWrapper: {
  type t
  let use: unit => t
  let wrap: (t, promise<'a>) => promise<'a>
} = {
  type t
  @module("#/components/Dialog/sheet-wrapper") external use: unit => t = "useSheetWrapper"
  external asFunction: t => promise<'a> => promise<'a> = "%identity"
  let wrap = (wrapper, promise) => asFunction(wrapper)(promise)
}

@module("#/lib/strings/errors")
external isCancelledError: Bindings.JsPromise.reason => bool = "isCancelledError"

type cropLog = {error: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logCropError: (string, cropLog) => unit = "error"

type libraryOperations = {
  requestPermission: unit => promise<bool>,
  beforePicker: unit => unit,
  pick: unit => promise<array<Image.pickerImage>>,
  shouldCrop: unit => bool,
  crop: Image.pickerImage => promise<Image.pickerImage>,
  onCropError: Bindings.JsPromise.reason => unit,
  compress: Image.pickerImage => promise<Image.pickerImage>,
  shouldPrefetch: unit => bool,
  prefetch: Image.pickerImage => promise<bool>,
  finish: Image.pickerImage => unit,
}

@module("./StepProfile/avatarLibraryNative")
external openAvatarLibrary: libraryOperations => promise<unit> = "openAvatarLibrary"

let randomColor =
  Catalog.avatarColors->Array.getUnsafe(
    Float.toInt(Math.floor(Math.random() * Int.toFloat(Array.length(Catalog.avatarColors)))),
  )

type nativePickedImage = {mime: string, height: float, width: float, path: string, size: float}

type props = {}

let \"StepProfile" = React.component((_props: props) => {
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let {requestPhotoAccessIfNeeded} = UsePermissions.usePhotoLibraryPermission()
  let requestNotificationsPermission = NotificationPermissionUi.useRequestNotificationsPermission()
  let creatorControl = BadgeUi.useDialogControl()
  let (error, setError) = Bindings.ReactState.useStringState("")
  let {state, dispatch} = State.useOnboardingInternalState()

  let initial: Avatar.avatar = {
    image: state.profileStepResults.image,
    placeholder: state.profileStepResults.creatorState
    ->Nullable.fromOption
    ->Nullable.toOption
    ->Option.mapOr(Catalog.emojiItems.at, creator => {
      let emoji = creator.emoji
      Bindings.JsValue.isTruthy(emoji) ? emoji : Catalog.emojiItems.at
    }),
    backgroundColor: state.profileStepResults.creatorState
    ->Nullable.fromOption
    ->Nullable.toOption
    ->Option.mapOr(randomColor, creator => {
      let color = creator.backgroundColor
      Bindings.JsValue.isTruthy(color) ? color : randomColor
    }),
    useCreatedAvatar: state.profileStepResults.isCreatedAvatar,
  }
  let (avatar, setAvatar) = Avatar.useAvatarState(initial)
  let canvasRef = React.useRef((Null.null: Null.t<PlaceholderCanvas.canvasRef>))
  React.useEffect1(() => {
    requestNotificationsPermission(#StartOnboarding)->ignore
    None
  }, [requestNotificationsPermission])
  let sheetWrapper = SheetWrapper.use()
  let openPicker = React.useCallback3(async opts => {
    let response = await SheetWrapper.wrap(
      sheetWrapper,
      PickerApi.launchImageLibraryOpen(
        dict{
          "exif": Bindings.JsValue.toUnknown(false),
          "shouldDownloadFromNetwork": Bindings.JsValue.toUnknown(true),
          "mediaTypes": Bindings.JsValue.toUnknown(["images"]),
          "quality": Bindings.JsValue.toUnknown(1),
          ...opts,
          "legacy": Bindings.JsValue.toUnknown(true),
          "preferredAssetRepresentationMode": Bindings.JsValue.toUnknown(PickerApi.automaticMode),
        },
      ),
    )
    switch PickerApi.assets(response)->Nullable.toOption->Option.flatMap(assets => assets[0]) {
    | Some(asset) if Bindings.JsValue.isTruthy(asset) =>
      try {
        let context = Manipulator.manipulate(PickerApi.uri(asset))
        let rendered = await Manipulator.renderAsync(context)
        let result = await Manipulator.saveAsync(
          rendered,
          Nullable.make({Manipulator.format: Manipulator.jpeg, compress: 1.}),
        )
        let height = Manipulator.renderedHeight(rendered)
        let width = Manipulator.renderedWidth(rendered)
        let path = result.uri
        let size = await UriSize.getUriSize(result.uri)
        let picked: nativePickedImage = {mime: "image/jpeg", height, width, path, size}
        [picked :> Image.pickerImage]
      } catch {
      | _ =>
        setError(
          l(Lingui.msgTag`This image could not be used. Try a different format like .jpg or .png.`),
        )
        []
      }
    | _ => []
    }
  }, (l, setError, sheetWrapper))

  let onContinue = React.useCallback3(async () => {
    let imageUri =
      avatar.image->Nullable.fromOption->Nullable.toOption->Option.map(image => image.path)
    // If the canvas never mounted, awaiting the missing capture still leaves
    // the same async continuation and onboarding can proceed with no image.
    let imageUri = if !Bindings.JsValue.isTruthy(imageUri) || avatar.useCreatedAvatar {
      await (
        switch canvasRef.current {
        | Null.Value(canvas) => canvas.capture()
        | Null.Null => Promise.resolve(None)
        }
      )
    } else {
      imageUri
    }
    switch imageUri {
    | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
      dispatch(
        State.SetProfileStepResults({
          image: avatar.image,
          imageUri: Some(uri),
          imageMime: avatar.image
          ->Nullable.fromOption
          ->Nullable.toOption
          ->Option.flatMap(image => Nullable.make(image.mime)->Nullable.toOption)
          ->Option.getOr("image/jpeg"),
          isCreatedAvatar: avatar.useCreatedAvatar,
          creatorState: Some({emoji: avatar.placeholder, backgroundColor: avatar.backgroundColor}),
        }),
      )
    | _ => ()
    }
    dispatch(State.Next({}))
    ax->PostUi.metric("onboarding:profile:nextPressed", dict{})
  }, (ax, avatar, dispatch))

  let onDoneCreating = React.useCallback1(() => {
    setAvatar(Avatar.Updates.clearPhoto)
    BadgeUi.close(creatorControl)
  }, [creatorControl])

  let openLibrary = React.useCallback5(() =>
    openAvatarLibrary({
      requestPermission: requestPhotoAccessIfNeeded,
      beforePicker: () => setError(""),
      pick: () =>
        SheetWrapper.wrap(
          sheetWrapper,
          openPicker(dict{"aspect": Bindings.JsValue.toUnknown([1, 1])}),
        ),
      shouldCrop: () => !ContactDiscoveryUi.isWeb,
      crop: image =>
        Picker.openCropper(
          dict{
            "imageUri": Bindings.JsValue.toUnknown(image.path),
            "shape": Bindings.JsValue.toUnknown("circle"),
            "aspectRatio": Bindings.JsValue.toUnknown(1. / 1.),
          },
        ),
      onCropError: reason => {
        if !isCancelledError(reason) {
          logCropError("Failed to crop avatar in onboarding", {error: reason})
        }
      },
      compress: image => Manip.compressIfNeeded(image, ProfileMediaUi.sizeConfig),
      shouldPrefetch: () => AccountSecurityUi.isNative,
      prefetch: image => Bindings.ExpoImage.prefetchOne(image.path),
      finish: image => setAvatar(prev => Avatar.Updates.setPhoto(prev, image)),
    })
  , (requestPhotoAccessIfNeeded, setAvatar, openPicker, setError, sheetWrapper))

  let onSecondaryPress = React.useCallback3(() => {
    if avatar.useCreatedAvatar {
      openLibrary()->ignore
    } else {
      BadgeUi.openDialog(creatorControl)
    }
  }, (avatar.useCreatedAvatar, creatorControl, openLibrary))
  let value: Avatar.context = React.useMemo1((): Avatar.context => {avatar, setAvatar}, [avatar])

  <AvatarPresentation
    value
    theme=t
    gtMobile
    error
    onContinue
    openLibrary
    creatorControl
    onSecondaryPress
    onDoneCreating
    canvasRef
  />
})

let make = \"StepProfile"
