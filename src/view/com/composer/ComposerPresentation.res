module Style = NativeStyle
module V = JsValue
module Ui = RescriptUi
module Animated = Reanimated
module View = NativeView
module Indicator = NativeControls.BareActivityIndicator
module Text = Ui.Text
module Admonition = AltTextUi.Admonition
module ProgressCircle = NativeProgress.Circle

type atoms = {
  flex_row: Style.t,
  align_center: Style.t,
  gap_xs: Style.t,
  gap_sm: Style.t,
  px_lg: Style.t,
  pt_lg: Style.t,
  pb_md: Style.t,
  p_sm: Style.t,
  bg_transparent: Style.t,
  text_md: Style.t,
  flex_1: Style.t,
  mt_2xs: Style.t,
  mb_sm: Style.t,
  mx_lg: Style.t,
  pb_sm: Style.t,
  px_md: Style.t,
  py_sm: Style.t,
  rounded_sm: Style.t,
  relative: Style.t,
  leading_snug: Style.t,
  absolute: Style.t,
  text_xs: Style.t,
  font_semi_bold: Style.t,
  justify_center: Style.t,
  ml_sm: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@module("#/env") external isGlass: bool = "IS_LIQUID_GLASS"
@module("#/env") external isWeb: bool = "IS_WEB"
@get external negative400: Ui.palette => string = "negative_400"
@get external negative500: Ui.palette => string = "negative_500"
@get external borderColor: Ui.colorAtom => string = "borderColor"
@get external textContrastLow: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"

module Button = {
  type props = {
    label: string,
    variant?: [#ghost],
    color: [#primary | #secondary],
    shape?: [#default | #round],
    size: [#tiny | #small],
    style?: Style.t,
    hoverStyle?: Style.t,
    onPress: unit => unit,
    disabled?: bool,
    accessibilityHint?: string,
    testID?: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {style: Style.t, maxFontSizeMultiplier: float, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = ComposerSettingsUi.ButtonIcon

module Drafts = {
  let make = DraftsButton.\"DraftsButton"
}

let styles = values => Style.Array(values)
let object = props => Style.Object(props)

let postBtnStyle = NativeApi.StyleSheet.create({
  "postBtn": object(
    dict{
      "borderRadius": V.toUnknown(20.),
      "paddingHorizontal": V.toUnknown(20.),
      "paddingVertical": V.toUnknown(6.),
      "marginLeft": V.toUnknown(12.),
    },
  ),
})["postBtn"]

type topBarProps = {
  isPublishing: bool,
  isSavingDraft: bool,
  publishingStage: string,
  canPost: bool,
  isReply: bool,
  isPublishQueued: bool,
  isThread: bool,
  onCancel: unit => unit,
  onPublish: unit => unit,
  onSelectDraft: DraftTypes.summary => unit,
  onSaveDraft: unit => promise<DraftsButton.saveResult>,
  onDiscard: unit => unit,
  isEmpty: bool,
  isDirty: bool,
  isEditingDraft: bool,
  canSaveDraft: bool,
  hasPoll: bool,
  textLength: float,
  topBarAnimatedStyle: Style.t,
  children?: React.element,
}

let \"ComposerTopBar" = (p: topBarProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let a = atoms
  <Animated.View style=p.topBarAnimatedStyle>
    <View
      style={styles([
        a.flex_row,
        a.align_center,
        a.gap_xs,
        isGlass ? styles([a.px_lg, a.pt_lg, a.pb_md]) : styles([a.p_sm]),
      ])}
    >
      <Button
        label={l(Lingui.msg({message: "Cancel"}))}
        variant=#ghost
        color=#primary
        shape=#default
        size=#small
        style={styles([
          object(dict{"paddingLeft": V.toUnknown(7.), "paddingRight": V.toUnknown(7.)}),
        ])}
        hoverStyle={styles([a.bg_transparent, object(dict{"opacity": V.toUnknown(0.5)})])}
        onPress=p.onCancel
        disabled=p.isSavingDraft
        accessibilityHint={l(Lingui.msg({message: "Closes post composer and discards post draft"}))}
      >
        <ButtonText style={styles([a.text_md])} maxFontSizeMultiplier=2.>
          {Lingui.trans(Lingui.msg({message: "Cancel"}))}
        </ButtonText>
      </Button>
      <View style=a.flex_1 />
      {if p.isPublishing {
        <>
          <Text style={styles([object(t.atoms.text_contrast_medium)])}>
            {React.string(p.publishingStage)}
          </Text>
          <View style=postBtnStyle>
            <Indicator />
          </View>
        </>
      } else {
        <>
          {p.isReply
            ? React.null
            : <Drafts
                onSelectDraft=p.onSelectDraft
                onSaveDraft=p.onSaveDraft
                onDiscard=p.onDiscard
                isEmpty=p.isEmpty
                isDirty=p.isDirty
                isEditingDraft=p.isEditingDraft
                isSaving=p.isSavingDraft
                canSaveDraft=p.canSaveDraft
                hasPoll=p.hasPoll
                textLength=p.textLength
              />}
          <Button
            testID="composerPublishBtn"
            label={if p.isReply {
              p.isThread
                ? l(
                    Lingui.msg({
                      message: "Publish replies",
                      comment: "Accessibility label for button to publish multiple replies in a thread",
                    }),
                  )
                : l(
                    Lingui.msg({
                      message: "Publish reply",
                      comment: "Accessibility label for button to publish a single reply",
                    }),
                  )
            } else {
              p.isThread
                ? l(
                    Lingui.msg({
                      message: "Publish posts",
                      comment: "Accessibility label for button to publish multiple posts in a thread",
                    }),
                  )
                : l(
                    Lingui.msg({
                      message: "Publish post",
                      comment: "Accessibility label for button to publish a single post",
                    }),
                  )
            }}
            color=#primary
            size=#small
            onPress=p.onPublish
            disabled={!p.canPost || p.isPublishQueued || p.isSavingDraft}
          >
            <ButtonText style={styles([a.text_md])} maxFontSizeMultiplier=2.>
              {if p.isReply {
                Lingui.trans(Lingui.msg({message: "Reply", context: "action"}))
              } else if p.isThread {
                Lingui.trans(Lingui.msg({message: "Post All", context: "action"}))
              } else {
                Lingui.trans(Lingui.msg({message: "Post", context: "action"}))
              }}
            </ButtonText>
          </Button>
        </>
      }}
    </View>
    {p.children->Option.getOr(React.null)}
  </Animated.View>
}

let \"ComposerTopBar" = React.component(\"ComposerTopBar")

type altTextProps = {error: string}

let \"AltTextReminder" = ({error}: altTextProps) =>
  <Admonition kind=#error style={styles([atoms.mt_2xs, atoms.mb_sm, atoms.mx_lg])}>
    {React.string(error)}
  </Admonition>

let \"AltTextReminder" = React.component(\"AltTextReminder")

type videoView = {mimeType: string}

type videoState = {
  status: string,
  progress: float,
  error?: string,
  jobId?: string,
  video: Nullable.t<videoView>,
}

// The banner reads only the common JS fields; retain the raw state object identity.
external fromVideo: ComposerVideoState.state => videoState = "%identity"
external fromIdle: ComposerVideoState.idleState => videoState = "%identity"

type errorProps = {
  error: string,
  videoState: videoState,
  clearError: unit => unit,
  clearVideo: unit => unit,
}

@get external jobIdValue: videoState => string = "jobId"

let \"ErrorBanner" = ({error: standardError, videoState, clearError, clearVideo}: errorProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let a = atoms
  let videoError = videoState.status == "error" ? videoState.error : None
  let error = V.isTruthy(standardError) ? Some(standardError) : videoError
  let onClearError = () => V.isTruthy(standardError) ? clearError() : clearVideo()
  switch error {
  | Some(error) if V.isTruthy(error) =>
    <Animated.View
      style={styles([a.px_lg, a.pb_sm])} entering=Animated.fadeIn exiting=Animated.fadeOut
    >
      <View
        style={styles([a.px_md, a.py_sm, a.gap_xs, a.rounded_sm, object(t.atoms.bg_contrast_25)])}
      >
        <View
          style={styles([
            a.relative,
            a.flex_row,
            a.gap_sm,
            object(dict{"paddingRight": V.toUnknown(48.)}),
          ])}
        >
          {React.jsx(
            SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
            dict{"fill": V.toUnknown(t.palette->negative400)},
          )}
          <Text
            style={styles([a.flex_1, a.leading_snug, object(dict{"paddingTop": V.toUnknown(1.)})])}
          >
            {React.string(error)}
          </Text>
          <Button
            label={l(Lingui.msg({message: "Dismiss error"}))}
            size=#tiny
            color=#secondary
            variant=#ghost
            shape=#round
            style={styles([
              a.absolute,
              object(dict{"top": V.toUnknown(0.), "right": V.toUnknown(0.)}),
            ])}
            onPress=onClearError
          >
            <ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
          </Button>
        </View>
        {if V.isTruthy(videoError) && V.isTruthy(videoState.jobId) {
          <Text
            style={styles([
              object(dict{"paddingLeft": V.toUnknown(28.)}),
              a.text_xs,
              a.font_semi_bold,
              a.leading_snug,
              object(t.atoms->textContrastLow),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Job ID: ${Lingui.Text(videoState->jobIdValue)}`)}
          </Text>
        } else {
          React.null
        }}
      </View>
    </Animated.View>
  | _ => React.null
  }
}

let \"ErrorBanner" = React.component(\"ErrorBanner")

type toolbarProps = {style: Style.t, children: React.element}

let \"ToolbarWrapper" = ({style, children}: toolbarProps) =>
  if isWeb {
    children
  } else {
    <Animated.View
      style
      entering={Animated.fadeIn->Animated.duration(400.)}
      exiting={Animated.fadeOut->Animated.duration(400.)}
    >
      {children}
    </Animated.View>
  }

let \"ToolbarWrapper" = React.component(\"ToolbarWrapper")

module Toolbar = {
  let make = \"ToolbarWrapper"
}

type videoProps = {state: ComposerVideoState.state}

let \"VideoUploadToolbar" = ({state}: videoProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let a = atoms
  let progress = state->ComposerVideoState.progress
  let isGif = switch state->ComposerVideoState.video->Nullable.toOption {
  | Some(video) => video.mimeType == "image/gif"
  | _ => false
  }
  let (text, wheelProgress) = switch state->ComposerVideoState.status {
  | "compressing" => (
      isGif
        ? l(Lingui.msg({message: "Compressing GIF..."}))
        : l(Lingui.msg({message: "Compressing video..."})),
      progress,
    )
  | "uploading" => (
      isGif
        ? l(Lingui.msg({message: "Uploading GIF..."}))
        : l(Lingui.msg({message: "Uploading video..."})),
      progress,
    )
  | "processing" => (
      isGif
        ? l(Lingui.msg({message: "Processing GIF..."}))
        : l(Lingui.msg({message: "Processing video..."})),
      progress,
    )
  | "error" => (l(Lingui.msg({message: "Error"})), 1.)
  | "done" => (
      isGif ? l(Lingui.msg({message: "GIF uploaded"})) : l(Lingui.msg({message: "Video uploaded"})),
      progress,
    )
  | _ => ("", progress)
  }
  <Toolbar
    style={styles([a.flex_row, a.align_center, object(dict{"paddingVertical": V.toUnknown(5.)})])}
  >
    {if state->ComposerVideoState.status == "done" {
      <Animated.View
        entering={Animated.zoomIn->Animated.duration(300.)}
        style={styles([
          a.align_center,
          a.justify_center,
          object(dict{"height": V.toUnknown(30.), "width": V.toUnknown(30.)}),
        ])}
      >
        {React.jsx(
          SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded",
          dict{"size": V.toUnknown("lg"), "fill": V.toUnknown(t.palette.primary_500)},
        )}
      </Animated.View>
    } else {
      <ProgressCircle
        size=30.
        borderWidth=1.
        borderColor={t.atoms.border_contrast_low->borderColor}
        color={state->ComposerVideoState.status == "error"
          ? t.palette->negative500
          : t.palette.primary_500}
        progress=wheelProgress
      />
    }}
    <Text style={styles([a.font_semi_bold, a.ml_sm])}>{React.string(text)}</Text>
  </Toolbar>
}

let \"VideoUploadToolbar" = React.component(\"VideoUploadToolbar")
