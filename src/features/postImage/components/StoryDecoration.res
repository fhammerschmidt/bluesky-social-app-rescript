module Style = NativeStyle

type sky = Const.sky
type glow = {color: string, opacity: float}
type skyData = {gradient: array<string>, clouds: (float, float, float), glow: glow}

let skies = dict{
  "day": {
    gradient: ["#0560FF", "#75AFFF"],
    clouds: (0.7, 1.0, 1.0),
    glow: {color: "#0560FF", opacity: 0.3},
  },
  "night": {
    gradient: ["#020A26", "#0E3378"],
    clouds: (0.18, 0.32, 0.42),
    glow: {color: "#020A26", opacity: 0.1},
  },
}

@get_index external skyData: (dict<skyData>, sky) => skyData = ""

@val external requireAsset: string => NativeControls.AssetImage.source = "require"
let cloudImage = requireAsset("../../../../assets/images/story_clouds.webp")
let cloudLayerCount = 3.0

module CloudLayer = {
  type props = {
    size: float,
    left: float,
    top: float,
    opacity: float,
    blur?: float,
    flip?: bool,
    onLoad: unit => unit,
  }

  let make = React.component(@directive("'use memo'") (props: props) =>
    <NativeControls.LoadableAssetImage
      source=cloudImage
      accessibilityIgnoresInvertColors=true
      blurRadius=props.blur
      onLoad=props.onLoad
      onError=props.onLoad
      style={Style.Array([
        RescriptUi.absolute,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(props.size),
            "height": JsValue.toUnknown(props.size),
            "left": JsValue.toUnknown(props.left),
            "top": JsValue.toUnknown(props.top),
            "opacity": JsValue.toUnknown(props.opacity),
            "transform": props.flip->Option.getOr(false)
              ? JsValue.toUnknown([dict{"scaleX": -1.0}])
              : JsValue.toUnknown(None),
          },
        ),
      ])}
    />
  )
}

type star = {left: float, top: float, size: float, opacity: float}

// Deterministic stars keep all captures of the same sky visually consistent.
let stars = JsArray.fromLengthWithIndex({length: 46.0}, (_, index) => {
  let index = Int.toFloat(index)
  let random = n => {
    let x = Math.sin(index * 12.9898 + n * 78.233) * 43758.5453
    x - Math.floor(x)
  }
  {
    left: random(1.0) * StoryGeometry.width,
    top: random(2.0) * StoryGeometry.height * 0.55,
    size: random(3.0) < 0.15 ? 2.0 : random(3.0) < 0.5 ? 1.4 : 1.0,
    opacity: 0.35 + random(4.0) * 0.6,
  }
})

module Stars = {
  type props = {}

  let make = React.component(@directive("'use memo'") (_props: props) => <>
    {stars
    ->JsArray.mapWithIndex((star, index) =>
      ReactElements.jsxNumericKey(
        NativeView.make,
        {
          style: Style.Array([
            RescriptUi.absolute,
            Style.Object(
              dict{
                "left": JsValue.toUnknown(star.left),
                "top": JsValue.toUnknown(star.top),
                "width": JsValue.toUnknown(star.size),
                "height": JsValue.toUnknown(star.size),
                "borderRadius": JsValue.toUnknown(star.size / 2.0),
                "opacity": JsValue.toUnknown(star.opacity),
                "backgroundColor": JsValue.toUnknown("#FFFFFF"),
              },
            ),
          ]),
        },
        Int.toFloat(index),
      )
    )
    ->React.array}
  </>)
}

module Sky = {
  type props = {sky: sky, onReady?: unit => unit}
  @get external readyCallback: props => Nullable.t<unit => unknown> = "onReady"

  let make = React.component(@directive("'use memo'") (props: props) => {
    let data = skyData(skies, props.sky)
    let (haze, main, bank) = data.clouds
    let onReady = readyCallback(props)
    let loadedLayers = React.useRef(0.0)
    // A broken cloud counts as loaded so it cannot block the whole preview.
    let onLayerLoad = React.useCallback1(() => {
      loadedLayers.current = loadedLayers.current + 1.0
      if loadedLayers.current === cloudLayerCount {
        switch onReady {
        | Nullable.Value(ready) => ready()->ignore
        | _ => ()
        }
      }
    }, [onReady])
    <>
      <ExpoLinearGradient.Swatch
        colors=data.gradient
        start={{x: 0.0, y: 0.0}}
        end={{x: 0.0, y: 1.0}}
        style=NativeApi.StyleSheet.absoluteFill
      />
      {props.sky === #night ? <Stars /> : ReactElements.falseNode}
      <NativeView
        style={Style.Array([
          NativeApi.StyleSheet.absoluteFill,
          Style.Object(
            dict{"transform": JsValue.toUnknown([dict{"translateY": StoryGeometry.height * 0.24}])},
          ),
        ])}
      >
        <CloudLayer
          size=720.0 left={-180.0} top={-170.0} opacity=haze blur=2.0 onLoad=onLayerLoad
        />
        <CloudLayer size=660.0 left={-150.0} top={-110.0} opacity=main onLoad=onLayerLoad />
        <CloudLayer
          size=620.0
          left={-130.0}
          top={StoryGeometry.height - 620.0 * 0.62}
          opacity=bank
          flip=true
          onLoad=onLayerLoad
        />
      </NativeView>
    </>
  })
}

module MarkWithType = {
  type props = {width: float, fill: string}

  @module("#/view/icons/LogomarkWithType")
  external make: React.component<props> = "LogomarkWithType"
}

module Logo = {
  type props = {sky: sky}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let glowWidth = StoryGeometry.logoWidth * 2.2
    let glowHeight = StoryGeometry.logoHeight * 5.0
    <NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        Style.Object(
          dict{
            "marginTop": JsValue.toUnknown(StoryGeometry.logoGap),
            "width": JsValue.toUnknown(StoryGeometry.logoWidth),
            "height": JsValue.toUnknown(StoryGeometry.logoHeight),
          },
        ),
      ])}
    >
      <NativeSvg.GradientCanvas
        width=glowWidth
        height=glowHeight
        style={Style.Array([
          RescriptUi.absolute,
          Style.Object(
            dict{
              "left": JsValue.toUnknown((StoryGeometry.logoWidth - glowWidth) / 2.0),
              "top": JsValue.toUnknown((StoryGeometry.logoHeight - glowHeight) / 2.0),
            },
          ),
        ])}
      >
        <NativeSvg.Defs>
          <NativeSvg.RadialGradient id="story-logo-glow" cx="50%" cy="50%" r="50%">
            <NativeSvg.Stop
              offset={NativeSvg.Text("0")}
              stopColor={skyData(skies, props.sky).glow.color}
              stopOpacity={skyData(skies, props.sky).glow.opacity}
            />
            <NativeSvg.Stop
              offset={NativeSvg.Text("1")}
              stopColor={skyData(skies, props.sky).glow.color}
              stopOpacity=0.0
            />
          </NativeSvg.RadialGradient>
        </NativeSvg.Defs>
        <NativeSvg.Ellipse
          cx={glowWidth / 2.0}
          cy={glowHeight / 2.0}
          rx={glowWidth / 2.0}
          ry={glowHeight / 2.0}
          fill="url(#story-logo-glow)"
        />
      </NativeSvg.GradientCanvas>
      <MarkWithType width=StoryGeometry.logoWidth fill="#FFFFFF" />
    </NativeView>
  })
}
