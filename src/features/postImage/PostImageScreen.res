module Style = NativeStyle
module Ui = PostImageScreenUi

let capture = (view, size: NativeEvents.size) =>
  Capture.captureView(
    view,
    {
      width: size.width * Int.toFloat(Const.\"STORY_PIXEL_RATIO"),
      height: size.height * Int.toFloat(Const.\"STORY_PIXEL_RATIO"),
    },
  )

let icon = (component, fill) =>
  React.jsx(component, dict{"size": JsValue.toUnknown("lg"), "fill": JsValue.toUnknown(fill)})

type preview = {uri: string, sky: Ui.sky}
type actionRequest = {action: Ui.action, task: unit => promise<Ui.outcome>, errorMessage: string}

let \"PostImage" = React.component((props: Ui.imageProps) => {
  let post = props.post
  let mode = props.mode
  let theme = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let insets = NativeSafeArea.useInsets()
  let controlsInset = Math.max(insets.bottom, 16.0)
  let gutter = 24.0
  let canShare = UseCanSharePostImage.useCanSharePostImage(post)
  let themeName = UseColorModeTheme.useThemeName()
  let (sky, setSky) = ReactState.useVariantState(themeName === #light ? #day : #night)
  let (busy, setBusy) = ReactState.useNullVariantState(Null.null)
  // Block an immediate second tap before the state update is committed.
  let isBusy = React.useRef(false)
  let storyRef = React.useRef(Nullable.null)
  let (area, setArea) = ReactState.useSizeState({width: 0.0, height: 0.0})
  let (frame, setFrame) = ReactState.useSizeState({width: 0.0, height: 0.0})
  let scale =
    frame.width > 0.0 ? Math.min(area.width / frame.width, area.height / frame.height) : 0.0
  // Wait for the sky and images before exposing or capturing a preview.
  let (isReady, setIsReady) = ReactState.useBoolState(false)
  let previewOpacity = Reanimated.useSharedValue(0.0)
  let previewStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"opacity": JsValue.toUnknown(Reanimated.get(previewOpacity))},
  ))
  let onReady = () => {
    setIsReady(true)
    Reanimated.set(previewOpacity, Reanimated.withTimingValue(1.0, {duration: 200.0}))
  }
  let makeImage = () => capture(storyRef, frame)

  // Draw twice so late-loading photos make it into the sharp preview.
  let (preview, setPreview) = ReactState.useNullRecordState(Null.null)
  let isLaidOut = area.width > 0.0
  let previewUri = React.useRef(Null.null)
  let releasePrevious = () =>
    if JsValue.isTruthy(previewUri.current) {
      Capture.releaseCapturedView(Null.getUnsafe(previewUri.current))
    }

  let showPreview = (uri, previewSky) => {
    releasePrevious()
    previewUri.current = Null.make(uri)
    setPreview(Null.make({uri, sky: previewSky}))
  }

  React.useEffect0(() => Some(releasePrevious))
  React.useEffect5(() =>
    if !canShare || !isReady {
      None
    } else {
      let cancelled = ref(false)
      let draw = () =>
        if JsValue.isTruthy(storyRef.current) {
          makeImage()
          ->JsPromise.thenDo(
            uri => {
              if cancelled.contents {
                Capture.releaseCapturedView(uri)
              } else {
                showPreview(uri, sky)
              }
            },
          )
          ->JsPromise.catchRaw(_ => ())
          ->ignore
        }
      let timers = [Timer.setTimeout(draw, 50.0), Timer.setTimeout(draw, 1200.0)]
      Some(
        () => {
          cancelled.contents = true
          timers->JsArray.forEach(Timer.clearTimeoutValue)
        },
      )
    }
  , (canShare, sky, isReady, frame.width, frame.height))
  let run = NativeControl.createSelectedAwaitFinallyGuard((request: actionRequest) =>
    if isBusy.current {
      None
    } else {
      isBusy.current = true
      setBusy(Null.make(request.action))
      let subject: Ui.subject = {
        uri: RescriptAtproto.PostView.uri(post),
        authorDid: ProfileModeration.did(PostModeration.author(post)),
        mode,
      }
      let failure = reason =>
        PostUi.metricEvent(
          analytics,
          MetricEvent.sharePostImageFailed,
          {
            uri: subject.uri,
            authorDid: subject.authorDid,
            mode: subject.mode,
            action: request.action,
            reason,
          },
        )->ignore
      Some({
        start: request.task,
        onSuccess: outcome =>
          switch outcome {
          | #done =>
            PostUi.metricEvent(
              analytics,
              request.action === #share
                ? MetricEvent.sharePostImageShare
                : MetricEvent.sharePostImageSave,
              {uri: subject.uri, authorDid: subject.authorDid, mode: subject.mode, sky},
            )->ignore
          | #notInstalled => failure(#notInstalled)
          | #noPermission => failure(#noPermission)
          },
        onFailure: error => {
          Ui.logError("PostImage: share failed", {safeMessage: error})
          failure(#error)
          RescriptUi.Toast.showRaw(JsValue.toUnknown(request.errorMessage), {kind: #error})
        },
        onFinally: () => {
          isBusy.current = false
          setBusy(Null.null)
        },
      })
    }
  )
  let onShareToInstagram = () =>
    run({
      action: #share,
      task: async () => {
        if !(await InstagramStory.isAvailable()) {
          RescriptUi.Toast.showRaw(
            JsValue.toUnknown(l(Lingui.msgTag`Instagram isn’t installed`)),
            {kind: #error},
          )
          #notInstalled
        } else {
          await InstagramStory.share({
            appId: Const.\"FACEBOOK_APP_ID",
            backgroundImage: await makeImage(),
          })
          #done
        }
      },
      errorMessage: l(Lingui.msgTag`Couldn’t open Instagram`),
    })
  let onShareImage = () =>
    run({
      action: #share,
      task: async () => {
        await ExpoSharing.shareAsync(await makeImage(), {mimeType: "image/png", uti: "public.png"})
        #done
      },
      errorMessage: l(Lingui.msgTag`Couldn’t share the image`),
    })
  let onSave = () =>
    run({
      action: #save,
      task: async () => {
        let permission = await Ui.requestPermissionsAsync(true)
        if !permission.granted {
          RescriptUi.Toast.showRaw(
            JsValue.toUnknown(l(Lingui.msgTag`Allow access to your photos to save the image`)),
            {kind: #error},
          )
          #noPermission
        } else {
          let uri = await makeImage()
          // The native copy owns its result; always release our temporary file.
          try {
            let _ = await ExpoMediaLibrary.createAsset(MediaLibrary.\"Asset", uri)
          } finally {
            Capture.releaseCapturedView(uri)
          }
          RescriptUi.Toast.showRaw(
            JsValue.toUnknown(l(Lingui.msgTag`Image saved to your photos`)),
            {kind: #success},
          )
          #done
        }
      },
      errorMessage: l(Lingui.msgTag`Couldn’t save the image`),
    })
  let textColor = RescriptUi.color(theme.atoms.text)
  let disabled = !isReady || busy !== Null.null
  <>
    <LayoutHeaderUi.Outer noBottomBorder=true>
      <LayoutHeaderUi.Slot>
        <Ui.Button
          label={l(Lingui.msgTag`Go back`)}
          size=#small
          variant=#ghost
          color=#secondary
          shape=#round
          onPress=props.onBack
          hitSlop=RescriptUi.hitSlop10
          style={Style.Array([
            RescriptUi.bgTransparent,
            Style.Object(dict{"marginLeft": JsValue.toUnknown(-3.0)}),
          ])}
        >
          {icon(SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded", textColor)}
        </Ui.Button>
      </LayoutHeaderUi.Slot>
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>
          {React.string(
            mode === #story
              ? l(
                  Lingui.msg({
                    message: "Instagram Story",
                    comment: "Title of the screen that shares a post to Instagram Stories",
                  }),
                )
              : l(Lingui.msgTag`Share as image`),
          )}
        </LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot>
        {canShare
          ? <Ui.Button
              testID="postImageSaveBtn"
              label={l(Lingui.msgTag`Save the image to your photos`)}
              size=#small
              variant=#ghost
              color=#secondary
              shape=#round
              disabled
              onPress={() => {
                onSave()->ignore
                JsValue.toUnknown()
              }}
              hitSlop=RescriptUi.hitSlop10
              style={Style.Array([
                RescriptUi.bgTransparent,
                Style.Object(dict{"right": JsValue.toUnknown(-3.0)}),
              ])}
            >
              {busy === Null.make(#save)
                ? <Ui.Loader size=#lg fill=textColor />
                : icon(Icons.\"Download_Stroke2_Corner2_Rounded", textColor)}
            </Ui.Button>
          : ReactElements.falseNode}
      </LayoutHeaderUi.Slot>
    </LayoutHeaderUi.Outer>
    {canShare
      ? <>
          <NativeView
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              Style.Object(dict{"paddingBottom": JsValue.toUnknown(8.0)}),
            ])}
          >
            <NativeView
              style={Style.Array([
                RescriptUi.absolute,
                Style.Object(
                  dict{
                    "inset": JsValue.toUnknown(0.0),
                    "marginHorizontal": JsValue.toUnknown(gutter),
                    "marginTop": JsValue.toUnknown(4.0),
                    "marginBottom": JsValue.toUnknown(12.0),
                  },
                ),
              ])}
              onLayout={event => setArea(event.nativeEvent["layout"])}
            />
            {!isReady
              ? <Ui.Loader size=#xl style={Style.Array([RescriptUi.absolute])} />
              : ReactElements.falseNode}
            {isLaidOut
              ? <Reanimated.View
                  style={Style.Array([
                    RescriptUi.overflowHidden,
                    mode === #story
                      ? Style.Array([
                          Ui.shadowLg(theme.atoms),
                          Style.Object(
                            dict{
                              "borderRadius": JsValue.toUnknown(16.0),
                              "borderCurve": JsValue.toUnknown("continuous"),
                            },
                          ),
                        ])
                      : Style.False,
                    Style.Object(
                      dict{
                        "width": JsValue.toUnknown(frame.width * scale),
                        "height": JsValue.toUnknown(frame.height * scale),
                      },
                    ),
                    previewStyle,
                  ])}
                >
                  <NativeView
                    pointerEvents=#none
                    onLayout={event => setFrame(event.nativeEvent["layout"])}
                    style={Style.Array([
                      RescriptUi.absolute,
                      Style.Object(
                        dict{
                          "top": JsValue.toUnknown(0.0),
                          "left": JsValue.toUnknown(0.0),
                          "transform": JsValue.toUnknown([
                            dict{"translateX": (frame.width * scale - frame.width) / 2.0},
                            dict{"translateY": (frame.height * scale - frame.height) / 2.0},
                            dict{"scale": scale},
                          ]),
                        },
                      ),
                    ])}
                  >
                    <StoryImage
                      ref={ReactRef.Object(storyRef)}
                      post
                      postNumbering={Nullable.make(props.postNumbering)}
                      sky
                      cardOnly={mode === #image}
                      onReady
                    />
                  </NativeView>
                  {switch preview {
                  | Null.Value(preview) if preview.sky === sky =>
                    <NativeControls.UriImage
                      source={{uri: preview.uri}}
                      accessibilityIgnoresInvertColors=true
                      style={Style.Array([
                        RescriptUi.absolute,
                        Style.Object(
                          dict{
                            "top": JsValue.toUnknown(0.0),
                            "left": JsValue.toUnknown(0.0),
                            "width": JsValue.toUnknown(frame.width * scale),
                            "height": JsValue.toUnknown(frame.height * scale),
                          },
                        ),
                      ])}
                    />
                  | _ => ReactElements.falseNode
                  }}
                </Reanimated.View>
              : ReactElements.falseNode}
          </NativeView>
          <NativeView
            style={Style.Array([
              RescriptUi.gapMd,
              RescriptUi.ptSm,
              Style.Object(
                dict{
                  "paddingBottom": JsValue.toUnknown(controlsInset),
                  "paddingHorizontal": JsValue.toUnknown(gutter),
                },
              ),
            ])}
          >
            <Ui.SegmentedRoot
              kind=#radio
              label={l(Lingui.msgTag`Background`)}
              style={Style.Array([Style.Object(dict{"flex": JsValue.toUnknown(0.0)})])}
              value=sky
              onChange=setSky
            >
              <Ui.SegmentedItem
                value=#day
                label={l(
                  Lingui.msg({
                    message: "Day",
                    comment: "Story background option: a daytime blue sky",
                  }),
                )}
              >
                <Ui.SegmentedIcon icon=Icons.\"Sun_Stroke2_Corner0_Rounded" />
                <Ui.SegmentedText>
                  {React.jsx(
                    Lingui.transComponent,
                    Lingui.msg({
                      message: "Day",
                      comment: "Story background option: a daytime blue sky",
                    }),
                  )}
                </Ui.SegmentedText>
              </Ui.SegmentedItem>
              <Ui.SegmentedItem
                value=#night
                label={l(
                  Lingui.msg({
                    message: "Night",
                    comment: "Story background option: a starry night sky",
                  }),
                )}
              >
                <Ui.SegmentedIcon icon=SvgIconMoon.\"Moon_Stroke2_Corner0_Rounded" />
                <Ui.SegmentedText>
                  {React.jsx(
                    Lingui.transComponent,
                    Lingui.msg({
                      message: "Night",
                      comment: "Story background option: a starry night sky",
                    }),
                  )}
                </Ui.SegmentedText>
              </Ui.SegmentedItem>
            </Ui.SegmentedRoot>
            {mode === #story
              ? <Ui.Button
                  testID="postImageInstagramBtn"
                  label={l(Lingui.msgTag`Share to your Instagram Story`)}
                  size=#large
                  color=#primary
                  disabled
                  onPress={() => {
                    onShareToInstagram()->ignore
                    JsValue.toUnknown()
                  }}
                >
                  <Ui.ButtonIcon
                    icon={busy === Null.make(#share)
                      ? Ui.loaderIcon
                      : SharePlatformGlyphs.\"InstagramGlyph"}
                  />
                  <BadgeUi.ButtonText>
                    {React.jsx(Lingui.transComponent, Lingui.msgTag`Share to Instagram`)}
                  </BadgeUi.ButtonText>
                </Ui.Button>
              : <Ui.Button
                  testID="postImageShareBtn"
                  label={l(Lingui.msgTag`Share the image`)}
                  size=#large
                  color=#primary
                  disabled
                  onPress={() => {
                    onShareImage()->ignore
                    JsValue.toUnknown()
                  }}
                >
                  <Ui.ButtonIcon
                    icon={busy === Null.make(#share)
                      ? Ui.loaderIcon
                      : SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
                  />
                  <BadgeUi.ButtonText>
                    {React.jsx(Lingui.transComponent, Lingui.msgTag`Share`)}
                  </BadgeUi.ButtonText>
                </Ui.Button>}
          </NativeView>
        </>
      : <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.pxXl,
          ])}
        >
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textCenter,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.jsx(
              Lingui.transComponent,
              Lingui.msgTag`This post can’t be shared as an image.`,
            )}
          </RescriptUi.Text>
        </NativeView>}
  </>
})

type props = Ui.screenProps

let \"PostImageScreen" = React.component((props: props) => {
  let route = Ui.route(props)
  let navigation = Ui.navigation(props)
  let params = Ui.params(route)
  let name = Ui.name(params)
  let rkey = Ui.rkey(params)
  let rawMode = Ui.mode(params)
  let opThreadPostIndex = Ui.opThreadPostIndex(params)
  let opThreadPostCount = Ui.opThreadPostCount(params)
  let mode = rawMode->Option.getOr(#image)
  let theme = RescriptUi.useTheme()
  let query = PostQueries.usePostQuery(
    Some(
      UrlHelpers.makeRecordUri(
        name,
        "app.bsky.feed.post",
        rkey,
      )->RescriptAtproto.AtUri.uriStringToString,
    ),
  )
  let post = ReactQuery.fullDataObserved(query)
  let isError = ReactQuery.fullErrorFlagObserved(query)
  <LayoutHeaderUi.Screen>
    {if JsValue.isTruthy(post) {
      React.jsx(
        \"PostImage",
        {
          post: Nullable.getUnsafe(post),
          postNumbering: Const.makeNumbering(~opThreadPostIndex, ~opThreadPostCount),
          mode,
          onBack: () => ReactNavigation.goBackResult(navigation),
        },
      )
    } else {
      <>
        <LayoutHeaderUi.Outer noBottomBorder=true>
          <LayoutHeaderUi.BackButton />
          <LayoutHeaderUi.Content />
          <LayoutHeaderUi.Slot />
        </LayoutHeaderUi.Outer>
        <NativeView
          style={Style.Array([RescriptUi.flex1, RescriptUi.alignCenter, RescriptUi.justifyCenter])}
        >
          {isError
            ? <RescriptUi.Text
                style={Style.Array([Style.Object(theme.atoms.text_contrast_medium)])}
              >
                {React.jsx(Lingui.transComponent, Lingui.msgTag`Couldn’t load this post.`)}
              </RescriptUi.Text>
            : <Ui.Loader size=#xl />}
        </NativeView>
      </>
    }}
  </LayoutHeaderUi.Screen>
})

let make = \"PostImageScreen"
