module Style = NativeStyle

type postNumbering = Const.numbering
type sky = Const.sky

type props = {
  ref: ReactRef.t<NativeView.node>,
  post: RescriptAtproto.PostView.t,
  postNumbering: Nullable.t<postNumbering>,
  sky: sky,
  cardOnly?: bool,
  onReady?: unit => unit,
}

@get external rawRef: props => ReactRef.t<NativeView.node> = "ref"
@get external post: props => RescriptAtproto.PostView.t = "post"
@get external numbering: props => Nullable.t<postNumbering> = "postNumbering"
@get external sky: props => sky = "sky"
@get external rawCardOnly: props => option<bool> = "cardOnly"
@get external readyCallback: props => Nullable.t<unit => unknown> = "onReady"
@get external recordText: PostPresentationUi.postRecord => Nullable.t<string> = "text"

@module("#/features/postImage/components/StoryCard")
external usePrefetchedImages: RescriptAtproto.PostView.t => bool = "usePrefetchedImages"

module StoryCard = {
  type props = {
    post: RescriptAtproto.PostView.t,
    postNumbering: Nullable.t<postNumbering>,
    text: string,
    record: Nullable.t<PostPresentationUi.postRecord>,
    sky: sky,
    mediaScale: float,
    onMediaLayout: float => unit,
  }

  @module("#/features/postImage/components/StoryCard")
  external make: React.component<props> = "StoryCard"
}

module Theme = {
  type props = {theme: [#dim | #light], children: React.element}
  @module("#/alf") external make: React.component<props> = "ThemeProvider"
}

type mediaLayout = {height: float, fullHeight: float}
let ignoreMediaLayout = (_: float) => ()

let \"StoryImage" = React.component((props: props) => {
  let captureRef = rawRef(props)
  let post = post(props)
  let postNumbering = numbering(props)
  let sky = sky(props)
  let cardOnly = rawCardOnly(props)->Option.getOr(false)
  let onReady = readyCallback(props)
  let (isSkyReady, setIsSkyReady) = ReactState.useBoolState(cardOnly)
  let isImagesReady = usePrefetchedImages(post)
  let hasCalledReady = React.useRef(false)
  ReactState.useEffectEveryRender(() => {
    if isSkyReady && isImagesReady && !hasCalledReady.current {
      hasCalledReady.current = true
      switch onReady {
      | Nullable.Value(ready) => ready()->ignore
      | _ => ()
      }
    }
  })
  let record = LexiconBindings.isType(
    PostPresentationUi.postSchema,
    RescriptAtproto.PostView.record(post),
  )
    ? PostPresentationUi.nullableRecord(post)
    : Nullable.undefined
  let text = switch record {
  | Nullable.Value(record) => recordText(record)->Nullable.toOption->Option.getOr("")
  | _ => ""
  }
  let heavy = JsValue.isTruthy(RescriptAtproto.PostView.embed(post)) || text->String.length > 140
  let safeBottom = heavy ? StoryGeometry.safeBottomHeavy : StoryGeometry.safeBottom
  let available = StoryGeometry.height - StoryGeometry.safeTop - safeBottom
  let (groupHeight, setGroupHeight) = ReactState.useFloatState(0.0)
  let (media, setMedia) = React.useState(() => {height: 0.0, fullHeight: 0.0})
  // Narrow the media first; only then shrink the whole card.
  let maxGroupHeight = available / StoryGeometry.fillWidthScale
  let restHeight = groupHeight - media.height
  let mediaScale =
    media.fullHeight > 0.0 && groupHeight > 0.0
      ? Math.min(
          1.0,
          Math.max(StoryGeometry.minMediaScale, (maxGroupHeight - restHeight) / media.fullHeight),
        )
      : 1.0
  // The original React Compiler keeps these native callbacks stable across fit updates.
  let onMediaLayout = React.useCallback0(height =>
    setMedia(
      previous => {
        height,
        fullHeight: JsValue.isTruthy(previous.fullHeight) ? previous.fullHeight : height,
      },
    )
  )
  let onSkyReady = React.useCallback0(() => setIsSkyReady(true))
  let onGroupLayout = React.useCallback0((event: NativeEvents.sizeEvent) =>
    setGroupHeight(event.nativeEvent["layout"].height)
  )
  let fit =
    groupHeight > 0.0
      ? Math.min(StoryGeometry.fillWidthScale, available / groupHeight)
      : StoryGeometry.fillWidthScale
  let theme = sky === #night ? #dim : #light
  if cardOnly {
    <NativeView.CaptureRef ref=captureRef collapsable=false style={Style.Array([RescriptUi.pXl])}>
      <Theme theme>
        <StoryCard
          post postNumbering text record sky mediaScale=1.0 onMediaLayout=ignoreMediaLayout
        />
      </Theme>
    </NativeView.CaptureRef>
  } else {
    <NativeView.CaptureRef
      ref=captureRef
      collapsable=false
      style={Style.Array([
        RescriptUi.overflowHidden,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(StoryGeometry.width),
            "height": JsValue.toUnknown(StoryGeometry.height),
          },
        ),
      ])}
    >
      <StoryDecoration.Sky sky onReady=onSkyReady />
      <NativeView
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(StoryGeometry.safeTop),
              "bottom": JsValue.toUnknown(safeBottom),
              "left": JsValue.toUnknown(StoryGeometry.safeSide),
              "right": JsValue.toUnknown(StoryGeometry.safeSide),
            },
          ),
        ])}
      >
        <NativeView
          onLayout=onGroupLayout
          style={Style.Array([
            RescriptUi.alignCenter,
            Style.Object(dict{"transform": JsValue.toUnknown([dict{"scale": fit}])}),
          ])}
        >
          <Theme theme>
            <StoryCard post postNumbering text record sky mediaScale onMediaLayout />
          </Theme>
          <StoryDecoration.Logo sky />
        </NativeView>
      </NativeView>
    </NativeView.CaptureRef>
  }
})

let make = \"StoryImage"
