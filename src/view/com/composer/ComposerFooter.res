module T = ComposerDraftTypes
module V = Bindings.JsValue
module Picker = Bindings.ExpoImagePicker
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Ui = RescriptUi
module View = Bindings.NativeView
module Video = ComposerVideoState

type inputRef = React.ref<Nullable.t<ComposerTextInputUi.api>>

type props = {
  post: T.post,
  dispatch: T.postAction => unit,
  canAddPoll: bool,
  showAddButton: bool,
  onError: string => unit,
  onSelectVideo: (string, Picker.asset) => unknown,
  onAddPost: unit => unit,
  currentLanguages: array<string>,
  onSelectLanguage: string => unit,
  languageNudgeAt: float,
  openGallery?: bool,
  textInputRef: inputRef,
}

type atoms = {
  flex_row: Style.t,
  py_xs: Style.t,
  align_center: Style.t,
  border_t: Style.t,
  justify_between: Style.t,
  gap_xs: Style.t,
  p_sm: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@get external borderContrastMedium: Ui.themeAtoms => Style.t = "border_contrast_medium"
type breakpoints = {gtPhone: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@get external pollsEnable: PostUi.features => string = "PollsEnable"
@module("#/env") external isWeb: bool = "IS_WEB"

@get external mediaKind: T.media => string = "type"
@get external mediaImages: T.media => array<T.image> = "images"
@get external mediaVideo: T.media => Nullable.t<Video.state> = "video"

type imageMeta = {path: string, width: float, height: float, mime: Nullable.t<string>}

@module("#/state/gallery")
external createComposerImage: imageMeta => promise<T.image> = "createComposerImage"

type logger
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, {"safeMessage": string}) => unit = "error"

type toastOptions = {@as("type") kind: [#warning]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"

module Camera = {
  type props = {disabled: bool, onAdd: array<T.image> => unit}
  @module("./photos/OpenCameraBtn") external make: React.component<props> = "OpenCameraBtn"
}

module GifButton = {
  let make = SelectGifBtn.\"SelectGifBtn"
}

module Progress = {
  let make = CharProgress.\"CharProgress"
}

module Toolbar = {
  let make = ComposerPresentation.\"ToolbarWrapper"
}

module VideoToolbar = {
  let make = ComposerPresentation.\"VideoUploadToolbar"
}

module PollButton = {
  type props = {onPress: unit => unit, disabled: bool}
  @module("#/features/polls/PollButton") external make: React.component<props> = "PollButton"
}

module EmojiRoot = {
  type props = {nextFocusRef: inputRef, children: React.element}
  @module("#/components/EmojiPicker") external make: React.component<props> = "Root"
}

module EmojiTrigger = {
  type props = {label: string, children: {"props": dict<unknown>} => React.element}
  @module("#/components/EmojiPicker") external make: React.component<props> = "Trigger"
}

module EmojiPicker = {
  @module("#/components/EmojiPicker") external make: React.component<dict<unknown>> = "Picker"
}

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    style: Style.t,
    variant: [#ghost],
    shape: [#round],
    color: [#primary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/components/Button") external rawButton: React.component<dict<unknown>> = "Button"
@get external accessibilityLabel: dict<unknown> => unknown = "accessibilityLabel"
let styles = values => Style.Array(values)

let \"ComposerFooter" = (
  {
    post,
    dispatch,
    canAddPoll,
    showAddButton,
    onSelectVideo,
    onAddPost,
    currentLanguages,
    onSelectLanguage,
    languageNudgeAt,
    ?openGallery,
    textInputRef,
  }: props,
) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {gtPhone} = useBreakpoints()
  let features = ax->PostUi.features
  let isPollsEnabled = features->PostUi.enabled(features->pollsEnable)
  let hasPoll = V.isTruthy(post.poll)
  let (selectedAssetsType, setSelectedAssetsType) = Bindings.ReactState.useOptionalVariantState(
    None,
  )
  let media = post.embed.media
  let kind = switch media {
  | Nullable.Value(value) => mediaKind(value)
  | _ => ""
  }
  let isImages = kind == "images" || kind == "gallery"
  let images = switch media {
  | Nullable.Value(value) if isImages => mediaImages(value)
  | _ => []
  }
  let video = switch media {
  | Nullable.Value(value) if kind == "video" => mediaVideo(value)
  | _ => Nullable.null
  }
  let isMaxImages = images->Array.length >= Composer.maxGalleryImages
  let isMaxVideos = V.isTruthy(video)
  let (selectedAssetsCount, isMediaSelectionDisabled) = if isImages {
    (images->Array.length->Int.toFloat, isMaxImages)
  } else if kind == "video" {
    (1., isMaxVideos)
  } else {
    (0., V.isTruthy(media))
  }
  let onImageAdd = ComposerMediaActions.useAddImagesWithCap(
    images->Array.length->Int.toFloat,
    dispatch,
  )
  let onSelectGif = React.useCallback1(gif => dispatch(T.EmbedAddGif({gif: gif})), [dispatch])
  if selectedAssetsType->Option.isSome && !V.isTruthy(media) {
    setSelectedAssetsType(None)
  }
  let onSelectAssets = React.useCallback3(
    async ({kind, assets, errors}: SelectMediaButton.selected) => {
      setSelectedAssetsType(kind)
      let kind = kind->Option.map(value => (value :> string))->Option.getOr("")
      if assets->Array.length > 0 {
        if kind == "image" {
          let selectedImages = []
          let _ = await assets
          ->Array.map(async image => {
            let composerImage = await createComposerImage({
              path: image->Picker.uri,
              width: image->Picker.width,
              height: image->Picker.height,
              mime: image->Picker.mimeType,
            })
            selectedImages->Array.push(composerImage)->ignore
          })
          ->Promise.all
          ->Bindings.JsPromise.catchRaw(e =>
            logger->logError(
              "createComposerImage failed",
              {"safeMessage": Bindings.JsPromise.errorMessage(e)},
            )
          )
          onImageAdd(selectedImages)
        } else if kind == "video" || kind == "gif" {
          onSelectVideo(post.id, assets->Array.getUnsafe(0))->ignore
        }
      }
      errors->Array.map(error => toast(error, {kind: #warning}))->ignore
    },
    (post.id, onSelectVideo, onImageAdd),
  )
  let a = atoms
  <View
    style={styles([
      a.flex_row,
      a.py_xs,
      Style.Object(dict{"paddingLeft": V.toUnknown(7.), "paddingRight": V.toUnknown(16.)}),
      a.align_center,
      a.border_t,
      Style.Object(t.atoms.bg),
      t.atoms->borderContrastMedium,
      a.justify_between,
    ])}
  >
    <View style={styles([a.flex_row, a.align_center])}>
      <Bindings.Reanimated.LayoutConfig skipEntering=true skipExiting=true>
        {switch video {
        | Nullable.Value(video) if V.isTruthy(video) && video->Video.status != "done" =>
          <VideoToolbar state=video />
        | _ =>
          <Toolbar style={styles([a.flex_row, a.align_center, a.gap_xs])}>
            <SelectMediaButton
              disabled=isMediaSelectionDisabled
              allowedAssetTypes=selectedAssetsType
              selectedAssetsCount
              onSelectAssets
              autoOpen=?openGallery
            />
            <Camera disabled={isImages ? isMaxImages : V.isTruthy(media)} onAdd=onImageAdd />
            <GifButton onSelectGif disabled={V.isTruthy(media)} />
            {if isPollsEnabled && canAddPoll {
              <PollButton
                onPress={() => {
                  dispatch(T.PollAdd({}))
                  if !PollState.hasVisibleText(post.richtext->Bindings.RichText.text) {
                    switch textInputRef.current {
                    | Nullable.Value(input) => input.focus()
                    | _ => ()
                    }
                  }
                }}
                disabled={hasPoll || Composer.hasRecordEmbed(post.embed)}
              />
            } else {
              React.null
            }}
            {if isWeb && gtPhone {
              <EmojiRoot nextFocusRef=textInputRef>
                <EmojiTrigger label={l(Lingui.msg({message: "Open emoji picker"}))}>
                  {child => {
                    let triggerProps = child["props"]
                    React.jsx(
                      rawButton,
                      dict{
                        "style": V.toUnknown(a.p_sm),
                        "label": triggerProps->accessibilityLabel,
                        "variant": V.toUnknown("ghost"),
                        "shape": V.toUnknown("round"),
                        "color": V.toUnknown("primary"),
                        ...triggerProps,
                        "children": V.toUnknown(
                          React.jsx(
                            SvgIconEmoji.\"EmojiArc_Stroke2_Corner0_Rounded",
                            dict{"size": V.toUnknown("lg")},
                          ),
                        ),
                      },
                    )
                  }}
                </EmojiTrigger>
                {React.jsx(EmojiPicker.make, dict{})}
              </EmojiRoot>
            } else {
              React.null
            }}
          </Toolbar>
        }}
      </Bindings.Reanimated.LayoutConfig>
    </View>
    <View style={styles([a.flex_row, a.align_center, a.justify_between])}>
      {if showAddButton {
        <Button
          label={l(Lingui.msg({message: "Add another post to thread"}))}
          onPress=onAddPost
          style={styles([a.p_sm])}
          variant=#ghost
          shape=#round
          color=#primary
        >
          {React.jsx(
            SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
            dict{"size": V.toUnknown("lg")},
          )}
        </Button>
      } else {
        React.null
      }}
      <PostLanguageSelect currentLanguages onSelectLanguage nudgeAt=languageNudgeAt />
      <Progress
        count={post.shortenedGraphemeLength->Int.toFloat}
        style={Style.Object(dict{"width": V.toUnknown(65.)})}
      />
    </View>
  </View>
}
