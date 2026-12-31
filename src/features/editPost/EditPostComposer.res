module Style = NativeStyle
module Ui = EditPostComposerUi
module PostView = RescriptAtproto.PostView

type props = {post: PostView.t, cancelRef: option<React.ref<Null.t<ComposerLifecycle.cancelRef>>>}

type innerProps = {
  post: PostView.t,
  record: Ui.record,
  cancelRef: option<React.ref<Null.t<ComposerLifecycle.cancelRef>>>,
}

@get external postValue: props => PostView.t = "post"

@get
external cancelRefValue: props => option<React.ref<Null.t<ComposerLifecycle.cancelRef>>> =
  "cancelRef"

@get external innerPost: innerProps => PostView.t = "post"
@get external innerRecord: innerProps => Ui.record = "record"

@get
external innerCancelRef: innerProps => option<React.ref<Null.t<ComposerLifecycle.cancelRef>>> =
  "cancelRef"

let useTimeRemaining = post => {
  let (remaining, setRemaining) = ReactState.useLazyFloatState(() =>
    EditPostUtil.getEditTimeRemainingForPost(post, None)
  )
  React.useEffect1(() => {
    let interval = Timer.setInterval(
      () => setRemaining(EditPostUtil.getEditTimeRemainingForPost(post, None)),
      1000.0,
    )
    Some(() => Timer.clearInterval(interval))
  }, [post])
  remaining
}

let useKeyboardVerticalOffset = () => {
  let insets = NativeSafeArea.useInsets()
  let offset = insets.bottom * -1.0
  if Ui.isIpad {
    offset
  } else if Ui.isIos {
    offset + (Ui.isLiquidGlass ? insets.top : insets.top == 20.0 ? 40.0 : insets.top + 10.0)
  } else {
    offset
  }
}

let styles = NativeApi.StyleSheet.create({
  "saveBtn": Style.Object(
    dict{
      "borderRadius": JsValue.toUnknown(20.0),
      "paddingHorizontal": JsValue.toUnknown(20.0),
      "paddingVertical": JsValue.toUnknown(6.0),
    },
  ),
})

let toast = (message, kind) => RescriptUi.Toast.showRaw(JsValue.toUnknown(message), {kind: kind})
let onFocus = () => ()
let onPhotoPasted = (_: string) => ()
let onNewLink = (_: string) => ()
let onInputError = err => toast(err, #error)

let \"Inner" = React.component(@directive("'use memo'") (props: innerProps) => {
  let post = innerPost(props)
  let record = innerRecord(props)
  let cancelRef = innerCancelRef(props)
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let insets = NativeSafeArea.useInsets()
  let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
  let profile = ProfileQueries.useProfileQuery({
    did: currentAccount->Option.map(account => account.BadgeUi.did),
  })->ReactQuery.fullDataObserved
  let {closeComposer} = Ui.useComposerControls()
  let {closeAllDialogs} = Ui.useDialogStateControlContext()
  let textInputRef = React.useRef(Nullable.null)
  let discardPromptControl = DraftUi.usePromptControl()
  let timeUpPromptControl = DraftUi.usePromptControl()
  let mutation = UseEditPostMutation.useEditPostMutation()
  let editPost = Ui.editPost(mutation)
  let isPending = Ui.editPending(mutation)
  let openedAt =
    ReactState.useLazyFloatState(() => Date.now())
    ->JsArray.BabelHead.fromPair
    ->JsArray.BabelHead.read
  let editableRecord = (record :> EditPostUtil.postRecord)
  let initialText =
    ReactState.useLazyStringState(() => EditPostUtil.getEditableText(editableRecord))
    ->JsArray.BabelHead.fromPair
    ->JsArray.BabelHead.read
  let initialLangs =
    ReactState.useLazyArrayState(() => record.langs->Nullable.getOr([]))
    ->JsArray.BabelHead.fromPair
    ->JsArray.BabelHead.read
  let initialImages =
    ReactState.useLazyArrayState(() =>
      EditPostUtil.getEditableImages({embed: Ui.postEmbed(post)}, editableRecord)
    )
    ->JsArray.BabelHead.fromPair
    ->JsArray.BabelHead.read
  let (richtext, setRichText) = SdkRichText.useLazyState(() => {
    let richtext = SdkRichText.makeText({text: initialText})
    SdkRichText.detectFacetsWithoutResolution(richtext)
    richtext
  })
  let initialLabels =
    ReactState.useLazyArrayState(() => EditPostUtil.getSelfLabels(editableRecord))
    ->JsArray.BabelHead.fromPair
    ->JsArray.BabelHead.read
  let (langs, setLangs) = ReactState.useArrayState(initialLangs)
  let (alts, setAlts) = ReactState.ArrayUpdate.useLazyState(() =>
    initialImages->JsArray.map(image => image.EditPostUtil.alt)
  )
  let (labels, setLabels) = ReactState.useArrayState(initialLabels)
  let timeRemaining = useTimeRemaining(post)
  let isTimeUp = timeRemaining == 0.0
  let isTimeRunningOut = timeRemaining <= 30000.0
  let textChanged = SdkRichText.text(richtext) !== initialText
  let langsChanged = langs->Array.join(",") !== initialLangs->Array.join(",")
  let altsChanged = alts->JsArray.someWithIndex((alt, index) => {
    let originalAlt = switch JsArray.getNullable(initialImages, index) {
    | Nullable.Value(image) => Nullable.make(image.alt)
    | _ => Nullable.undefined
    }
    Nullable.make(alt) !== originalAlt
  })
  let labelsChanged = labels->JsArray.some(label => !(initialLabels->Array.includes(label)))
  let isChanged = textChanged || langsChanged || altsChanged || labelsChanged
  let graphemeLength = React.useMemo1(
    () => richtext->RichTextManip.shortenLinks->SdkRichText.graphemeLength->Int.toFloat,
    [richtext],
  )
  let hasContent =
    JsValue.isTruthy(SdkRichText.text(richtext)->String.trim->String.length) ||
    JsValue.isTruthy(record.embed)
  // Match the original production React Compiler dependency keys.
  let getSessionMetric = React.useCallback6((): PostMetricPayloads.editSession => {
    uri: PostView.uri(post),
    textChanged,
    langsChanged,
    altTextChanged: altsChanged,
    labelsAdded: labelsChanged,
    timeRemainingMs: EditPostUtil.getEditTimeRemainingForPost(post, None),
    durationMs: Date.now() - openedAt,
  }, (altsChanged, labelsChanged, langsChanged, openedAt, post, textChanged))
  let canSave =
    isChanged && hasContent && graphemeLength <= Ui.maxGraphemeLength && !isTimeUp && !isPending
  let hasHandledTimeUp = React.useRef(false)
  // The composer remains mounted while its iOS sheet slides out.
  let close = React.useCallback1(() => {
    hasHandledTimeUp.current = true
    closeComposer()
  }, [closeComposer])
  let cancel = React.useCallback3(() => {
    PostUi.metricEvent(analytics, MetricEvent.postEditCancel, getSessionMetric())->ignore
    close()
  }, (analytics, close, getSessionMetric))
  let onPressCancel = React.useCallback5(() => {
    if !isPending {
      let closedPopup = switch textInputRef.current {
      | Nullable.Value(input) => input.ComposerTextInputUi.maybeClosePopup()
      | _ => false
      }
      if !closedPopup {
        if isChanged {
          closeAllDialogs()->ignore
          NativeApi.Keyboard.dismiss()
          BadgeUi.openDialog(discardPromptControl)
        } else {
          cancel()
        }
      }
    }
  }, (cancel, closeAllDialogs, discardPromptControl, isChanged, isPending))
  ReactState.useImperativeHandleEveryRender(cancelRef, () => {
    ComposerLifecycle.onPressCancel: onPressCancel,
  })
  React.useEffectOnEveryRender(() => {
    if Ui.isAndroid {
      let sub = NativeApi.BackHandler.addHardwareBackListener(
        () => {
          if !closeAllDialogs() {
            onPressCancel()
          }
          true
        },
      )
      Some(() => NativeApi.BackHandler.remove(sub))
    } else {
      None
    }
  })
  React.useEffect6(() => {
    if isTimeUp && !isPending && !hasHandledTimeUp.current {
      hasHandledTimeUp.current = true
      PostUi.metricEvent(analytics, MetricEvent.postEditTimeUp, getSessionMetric())->ignore
      closeAllDialogs()->ignore
      NativeApi.Keyboard.dismiss()
      BadgeUi.openDialog(timeUpPromptControl)
    }
    None
  }, (analytics, getSessionMetric, isTimeUp, isPending, closeAllDialogs, timeUpPromptControl))
  // TextInput.web registers this callback with its native event emitter.
  let onPressSave = ReactState.useCallback12(() => {
    if canSave {
      // Snapshot the timings when Save was pressed, before waiting for AppView.
      let sessionMetric = getSessionMetric()
      editPost(
        {
          post,
          richtext: textChanged ? Nullable.make(richtext) : Nullable.undefined,
          langs,
          alts,
          labels,
        },
        {
          onSuccess: () => {
            PostUi.metricEvent(analytics, MetricEvent.postEditSave, sessionMetric)->ignore
            toast(translate(Lingui.msg({message: "Your post was edited"})), #success)
            close()
          },
          onError: error => {
            let kind = Ui.errorKind(error)
            PostUi.metricEvent(
              analytics,
              MetricEvent.postEditError,
              {
                uri: sessionMetric.uri,
                textChanged: sessionMetric.textChanged,
                langsChanged: sessionMetric.langsChanged,
                altTextChanged: sessionMetric.altTextChanged,
                labelsAdded: sessionMetric.labelsAdded,
                timeRemainingMs: sessionMetric.timeRemainingMs,
                durationMs: sessionMetric.durationMs,
                reason: kind,
              },
            )->ignore
            switch Ui.errorKind(error) {
            | #PostChanged =>
              toast(
                translate(
                  Lingui.msg({
                    message: "This post changed since you started editing it. Close the editor and try again.",
                  }),
                ),
                #error,
              )
            | #NotConfirmed =>
              toast(
                translate(
                  Lingui.msg({
                    message: "We couldn’t confirm your edit went through. Refresh in a moment to check whether it saved.",
                  }),
                ),
                #warning,
              )
              close()
            | #Unknown =>
              toast(
                translate(Lingui.msg({message: "Something went wrong. Please try again."})),
                #error,
              )
            }
          },
        },
      )
    }
  }, (
    translate,
    alts,
    analytics,
    canSave,
    close,
    editPost,
    getSessionMetric,
    labels,
    langs,
    post,
    richtext,
    textChanged,
  ))
  let onChangeAlt = React.useCallback1(
    (index, alt) =>
      setAlts(
        ReactState.ArrayUpdate.Modify(
          previous => previous->JsArray.mapWithIndex((value, i) => i == index ? alt : value),
        ),
      ),
    [setAlts],
  )
  let onSelectLanguage = React.useCallback1(
    language => setLangs(Ui.toPostLanguages(language)),
    [setLangs],
  )
  let hasImages = JsArray.rawLength(initialImages) > 0.0
  let readOnlyEmbed = React.useMemo1(
    () =>
      EditPostImages.hasImagesEmbed(Ui.postEmbed(post))
        ? EditPostImages.getQuoteEmbed(Ui.postEmbed(post))
        : Ui.postEmbed(post),
    [Ui.postEmbed(post)],
  )
  <ComposerFrame.Portal>
    <NativeKeyboardController.AvoidingView
      testID="editPostView"
      behavior={Ui.isIos ? #padding : #height}
      keyboardVerticalOffset={useKeyboardVerticalOffset()}
      automaticOffset=Ui.isIpad
      style=RescriptUi.flex1
    >
      <NativeView.ModalContainer
        style={Style.Array([
          RescriptUi.flex1,
          Style.Object(
            dict{
              "paddingTop": JsValue.toUnknown(Ui.isAndroid || Ui.isIpad ? insets.top : 0.0),
              "paddingBottom": JsValue.toUnknown(insets.bottom),
            },
          ),
        ])}
        ariaModal=true
        accessibilityViewIsModal=true
      >
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
            Ui.isLiquidGlass
              ? Style.Array([RescriptUi.pxLg, RescriptUi.ptLg, RescriptUi.pbMd])
              : Style.Array([RescriptUi.pSm]),
          ])}
        >
          <ComposerPresentation.Button
            label={translate(Lingui.msg({message: "Cancel"}))}
            variant=#ghost
            color=#primary
            shape=#default
            size=#small
            style={Style.Array([
              Style.Object(
                dict{"paddingLeft": JsValue.toUnknown(7.0), "paddingRight": JsValue.toUnknown(7.0)},
              ),
            ])}
            hoverStyle={Style.Array([
              RescriptUi.bgTransparent,
              Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}),
            ])}
            onPress=onPressCancel
            disabled=isPending
            accessibilityHint={translate(
              Lingui.msg({message: "Closes the editor and discards your changes"}),
            )}
          >
            <ComposerPresentation.ButtonText
              style={Style.Array([RescriptUi.textMd])} maxFontSizeMultiplier=2.0
            >
              {Lingui.trans(Lingui.msg({message: "Cancel"}))}
            </ComposerPresentation.ButtonText>
          </ComposerPresentation.Button>
          <NativeView style=RescriptUi.flex1 />
          <NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
          >
            <RescriptUi.Text
              testID="editPostTimeRemaining"
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontMedium,
                RescriptUi.leadingSnug,
                isTimeRunningOut
                  ? Style.Object(
                      dict{"color": JsValue.toUnknown(RescriptUi.negative500(theme.palette))},
                    )
                  : Style.Object(theme.atoms.text_contrast_medium),
                Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])}),
              ])}
              accessibilityLabel={translate(
                Lingui.msgTag`Time left to edit: ${Lingui.Text(
                  EditPostUtil.formatTimeRemaining(timeRemaining),
                )}`,
              )}
              accessibilityHint=""
            >
              {React.string(EditPostUtil.formatTimeRemaining(timeRemaining))}
            </RescriptUi.Text>
            {isPending
              ? <NativeView style={styles["saveBtn"]}>
                  <NativeControls.DefaultSpinner />
                </NativeView>
              : <ComposerPresentation.Button
                  testID="editPostSaveBtn"
                  label={translate(Lingui.msg({message: "Save edited post"}))}
                  color=#primary
                  size=#small
                  onPress=onPressSave
                  disabled={!canSave}
                >
                  <ComposerPresentation.ButtonText
                    style={Style.Array([RescriptUi.textMd])} maxFontSizeMultiplier=2.0
                  >
                    {Lingui.trans(Lingui.msg({message: "Edit post", context: "action"}))}
                  </ComposerPresentation.ButtonText>
                </ComposerPresentation.Button>}
          </NativeView>
        </NativeView>
        <NativeControls.ScrollView
          style=RescriptUi.flex1
          contentContainerStyle=RescriptUi.flexGrow
          keyboardShouldPersistTaps=#always
        >
          <NativeView
            style={Style.Array([
              RescriptUi.mxLg,
              RescriptUi.mbLg,
              !JsValue.isTruthy(Ui.postEmbed(post)) && AppEnv.isNative
                ? RescriptUi.flexGrow
                : Style.False,
            ])}
          >
            <NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                AppEnv.isNative ? RescriptUi.flex1 : Style.False,
              ])}
            >
              {
                let avatar = switch profile {
                | Nullable.Value(profile) => ProfileModeration.avatar(profile)
                | _ => Nullable.undefined
                }
                let kind = switch profile {
                | Nullable.Value(profile) =>
                  switch ProfileModeration.associated(profile) {
                  | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
                  | _ => #user
                  }
                | _ => #user
                }
                <UserAvatar
                  avatar=?{ReactElements.optionalNullProp(avatar)}
                  size=42.0
                  kind
                  style={Style.Array([RescriptUi.mtXs])}
                />
              }
              <TextInput
                ref={ReactRef.Object(textInputRef)}
                style={Style.Array([RescriptUi.ptXs])}
                richtext
                placeholder={translate(Lingui.msg({message: "What's up?"}))}
                autoFocus=true
                webForceMinHeight=false
                hasRightPadding=false
                isActive=true
                setRichText
                onFocus
                onPhotoPasted
                onNewLink
                onError=onInputError
                onPressPublish={ComposerTextInputUi.noArgPublish(onPressSave)}
                accessible=true
                accessibilityLabel={translate(Lingui.msg({message: "Edit post text"}))}
                accessibilityHint=""
              />
            </NativeView>
            {hasImages
              ? <EditPostImages images=initialImages alts onChangeAlt />
              : ReactElements.falseNode}
            {JsValue.isTruthy(readOnlyEmbed)
              ? <NativeView
                  style={Style.Array([hasImages ? RescriptUi.ptLg : RescriptUi.ptMd])}
                  pointerEvents=#none
                >
                  {<PostEmbed {...Ui.embedProps(~embed=Nullable.getUnsafe(readOnlyEmbed))} />}
                </NativeView>
              : ReactElements.FalsyChild.make(JsValue.toUnknown(readOnlyEmbed))}
          </NativeView>
        </NativeControls.ScrollView>
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.gapSm,
            RescriptUi.pSm,
            Style.Object(theme.atoms.bg),
          ])}
        >
          <EditInteractionSettingsBtn post record={record :> PostPresentationUi.postRecord} />
          {EditPostUtil.canAddSelfLabels(editableRecord)
            ? <LabelsBtn labels lockedLabels=initialLabels onChange=setLabels />
            : ReactElements.falseNode}
        </NativeView>
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.pyXs,
            Style.Object(
              dict{"paddingLeft": JsValue.toUnknown(7.0), "paddingRight": JsValue.toUnknown(16.0)},
            ),
            RescriptUi.alignCenter,
            RescriptUi.justifyBetween,
            RescriptUi.borderT,
            Style.Object(theme.atoms.bg),
            Style.Object(theme.atoms.border_contrast_medium),
          ])}
        >
          <NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
          >
            <SelectMediaButton
              disabled=true allowedAssetTypes=None selectedAssetsCount=0.0 onSelectAssets={_ => ()}
            />
            <OpenCameraBtn disabled=true onAdd={_ => ()} />
            <SelectGifBtn disabled=true onSelectGif={_ => ()} />
          </NativeView>
          <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
            <PostLanguageSelect currentLanguages=langs onSelectLanguage />
            <CharProgress
              count=graphemeLength style={Style.Object(dict{"width": JsValue.toUnknown(65.0)})}
            />
          </NativeView>
        </NativeView>
      </NativeView.ModalContainer>
      <DraftUi.Prompt.Basic
        control=discardPromptControl
        title={translate(Lingui.msg({message: "Discard changes?"}))}
        description={translate(Lingui.msg({message: "Your post will stay as it was."}))}
        confirmButtonCta={translate(Lingui.msg({message: "Discard"}))}
        confirmButtonColor=#negative
        onConfirm=cancel
      />
      <DraftUi.Prompt.Outer control=timeUpPromptControl onClose=closeComposer>
        <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.ptLg, RescriptUi.pbLg])}>
          <Hourglass />
        </NativeView>
        <DraftUi.Prompt.Content>
          <DraftUi.Prompt.Title
            style={Style.Array([
              RescriptUi.selfCenter,
              RescriptUi.textCenter,
              RescriptUi.pbLg,
              Style.Object(dict{"maxWidth": JsValue.toUnknown(240.0)}),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "The time for making edits has ended."}))}
          </DraftUi.Prompt.Title>
        </DraftUi.Prompt.Content>
        <DraftUi.Prompt.Actions>
          <DraftUi.Prompt.Action
            cta={translate(Lingui.msg({message: "Okay"}))} onPress={() => ()} color=#primary
          />
        </DraftUi.Prompt.Actions>
      </DraftUi.Prompt.Outer>
    </NativeKeyboardController.AvoidingView>
  </ComposerFrame.Portal>
})

let \"EditPostComposer" = React.component(@directive("'use memo'") (props: props) => {
  let post = postValue(props)
  let cancelRef = cancelRefValue(props)
  let record = LexiconBindings.isType(Ui.postSchema, PostView.record(post))
    ? Ui.postRecord(post)
    : Nullable.undefined
  JsValue.isTruthy(record)
    ? React.jsx(\"Inner", {post, record: Nullable.getUnsafe(record), cancelRef})
    : React.null
})

let make = \"EditPostComposer"
