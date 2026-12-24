module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated
module View = Bindings.NativeView
module Pressable = Bindings.NativePressable.DynamicImage

@module("#/env") external isNative: bool = "IS_NATIVE"

@module("#/state/preferences/large-alt-badge")
external useLargeAltBadgeEnabled: unit => bool = "useLargeAltBadgeEnabled"

type constrainedProps = {
  aspectRatio: float,
  fullBleed?: bool,
  minMobileAspectRatio?: float,
  showPlaceholder?: bool,
  children: React.element,
}

@get external minAspectValue: constrainedProps => Nullable.t<float> = "minMobileAspectRatio"

let \"ConstrainedImage" = React.component((props: constrainedProps) => {
  let aspectRatio = props.aspectRatio
  let fullBleed = props.fullBleed
  let children = props.children
  let minMobileAspectRatio = minAspectValue(props)
  let showPlaceholder = props.showPlaceholder->Option.getOr(true)
  let theme = RescriptUi.useTheme()
  // The percentage padding controls the image height.
  let outerAspectRatio = React.useMemo2(() => {
    let ratio = isNative
      ? Math.min(1. / aspectRatio, minMobileAspectRatio->Nullable.toOption->Option.getOr(16. / 9.))
      : Math.min(1. / aspectRatio, 1.)
    `${JsValue.toString(ratio * 100.)}%`
  }, (aspectRatio, minMobileAspectRatio))
  <View style={Style.Array([RescriptUi.wFull])}>
    <View
      style={Style.Array([
        RescriptUi.overflowHidden,
        Style.Object(dict{"paddingTop": JsValue.toUnknown(outerAspectRatio)}),
      ])}
    >
      <View style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, RescriptUi.flexRow])}>
        <View
          style={Style.Array([
            RescriptUi.hFull,
            RescriptUi.roundedMd,
            RescriptUi.overflowHidden,
            showPlaceholder ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
            fullBleed->Option.getOr(false)
              ? RescriptUi.wFull
              : Style.Object(dict{"aspectRatio": JsValue.toUnknown(aspectRatio)}),
          ])}
        >
          {children}
        </View>
      </View>
    </View>
  </View>
})

module Constrained = {
  let make = \"ConstrainedImage"
}

type dimensions = MediaUtil.dimensions
type animatedRef = Animated.animatedRef

type props = {
  image: Post.viewImage,
  crop?: [#none | #square | #constrained],
  onPress?: (animatedRef, Null.t<dimensions>) => unit,
  onLongPress?: unit => unit,
  onPressIn?: unit => unit,
  onContainerRef?: animatedRef => unit,
  onDimsChange?: dimensions => unit,
}

@get
external onPressValue: props => Nullable.t<(animatedRef, Null.t<dimensions>) => unit> = "onPress"

@get external onContainerRefValue: props => Nullable.t<animatedRef => unit> = "onContainerRef"
@get external onDimsChangeValue: props => Nullable.t<dimensions => unit> = "onDimsChange"

let \"AutoSizedImage" = React.component((props: props) => {
  let image = props.image
  let crop = props.crop->Option.getOr(#constrained)
  let onPress = onPressValue(props)
  let onLongPress = props.onLongPress
  let onPressIn = props.onPressIn
  let onContainerRef = onContainerRefValue(props)
  let onDimsChange = onDimsChangeValue(props)
  let theme = RescriptUi.useTheme()
  let translate = Lingui.useLingui().translate
  let largeAlt = useLargeAltBadgeEnabled()
  let containerRef = Animated.useViewAnimatedRef()
  let fetchedDimsRef = React.useRef(Null.null)
  React.useEffect2(() => {
    switch onContainerRef {
    | Nullable.Value(callback) => callback(containerRef)
    | _ => ()
    }
    None
  }, (containerRef, onContainerRef))

  let aspectRatio = switch image.aspectRatio {
  | Nullable.Value(dims) if JsValue.isTruthy(dims) =>
    let ratio = dims.width / dims.height
    Float.isNaN(ratio) ? None : Some(ratio)
  | _ => None
  }
  let constrained = ref(None)
  let max = ref(None)
  let rawIsCropped = ref(None)
  switch aspectRatio {
  | Some(ratio) =>
    let constrainedRatio = Math.max(ratio, 1. / 2.) // max 1:2 in feeds
    constrained := Some(constrainedRatio)
    max := Some(Math.max(ratio, 0.25)) // max 1:4 in thread
    rawIsCropped := Some(ratio < constrainedRatio)
  | None => ()
  }
  let cropDisabled = crop === #none
  let isCropped = switch rawIsCropped.contents {
  | Some(value) => Some(value && !cropDisabled)
  | None => None
  }
  let isContain = aspectRatio === None
  let hasAlt = JsValue.isTruthy(image.alt)

  // The ref'd view carries the placeholder so the lightbox can hide both.
  let contents =
    <Animated.StyledRefView
      ref=containerRef
      collapsable=false
      style={Style.Array([
        Style.Object(dict{"flex": JsValue.toUnknown(1)}),
        Style.Object(theme.atoms.bg_contrast_25),
      ])}
    >
      <Bindings.ExpoImage.SizedImage
        contentFit={isContain ? #contain : #cover}
        style={Style.Array([RescriptUi.wFull, RescriptUi.hFull])}
        source={image.thumb}
        accessible=true
        accessibilityIgnoresInvertColors=true
        accessibilityLabel={image.alt}
        accessibilityHint=""
        onLoad={event => {
          if !isContain {
            let dims: dimensions = {width: event.source.width, height: event.source.height}
            fetchedDimsRef.current = Null.make(dims)
            switch onDimsChange {
            | Nullable.Value(callback) => callback(dims)
            | _ => ()
            }
          }
        }}
        loading=#lazy
        useAppleWebpCodec=true
      />
      <MediaInsetBorder />
      {if hasAlt || isCropped->Option.getOr(false) {
        <View.AccessibilityView
          accessible=false
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.flexRow,
            Style.Object(
              dict{
                "bottom": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                "right": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                "gap": JsValue.toUnknown(3),
              },
            ),
            largeAlt ? Style.Array([Style.Object(dict{"gap": JsValue.toUnknown(4)})]) : Style.False,
          ])}
        >
          {switch isCropped {
          | Some(true) =>
            <View.AccessibilityView
              accessible=false
              style={Style.Array([
                RescriptUi.roundedSm,
                RescriptUi.pXs,
                Style.Object(theme.atoms.bg_contrast_25),
                Style.Object(
                  dict{"padding": JsValue.toUnknown(3), "opacity": JsValue.toUnknown(0.8)},
                ),
                largeAlt
                  ? Style.Array([Style.Object(dict{"padding": JsValue.toUnknown(5)})])
                  : Style.False,
              ])}
            >
              {React.jsx(
                SvgIconArrowsDiagonal.\"ArrowsDiagonalOut_Stroke2_Corner0_Rounded",
                dict{
                  "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_high)),
                  "width": JsValue.toUnknown(largeAlt ? 18 : 12),
                },
              )}
            </View.AccessibilityView>
          | Some(false) => Bindings.ReactElements.falseNode
          | None => Bindings.ReactElements.undefined
          }}
          {hasAlt
            ? <View.AccessibilityView
                accessible=false
                style={Style.Array([
                  RescriptUi.justifyCenter,
                  RescriptUi.roundedSm,
                  RescriptUi.pXs,
                  Style.Object(theme.atoms.bg_contrast_25),
                  Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
                  largeAlt
                    ? Style.Array([Style.Object(dict{"padding": JsValue.toUnknown(6)})])
                    : Style.False,
                ])}
              >
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.fontBold,
                    largeAlt
                      ? RescriptUi.textXs
                      : Style.Object(dict{"fontSize": JsValue.toUnknown(8)}),
                  ])}
                >
                  {Lingui.trans(Lingui.msg({message: "ALT"}))}
                </RescriptUi.Text>
              </View.AccessibilityView>
            : Bindings.ReactElements.falseNode}
        </View.AccessibilityView>
      } else {
        React.null
      }}
    </Animated.StyledRefView>

  if cropDisabled {
    <Pressable
      onPress={() =>
        switch onPress {
        | Nullable.Value(callback) => callback(containerRef, fetchedDimsRef.current)
        | _ => ()
        }}
      onLongPress
      onPressIn
      accessibilityLabel={image.alt}
      accessibilityHint={translate(Lingui.msg({message: "Views full image"}))}
      accessibilityRole=#button
      android_ripple={{
        color: RescriptUi.alpha(RescriptUi.backgroundColor(theme.atoms.bg), 0.2),
        foreground: true,
      }}
      style={({pressed}) => Style.Array([
        RescriptUi.wFull,
        RescriptUi.roundedMd,
        RescriptUi.overflowHidden,
        Style.Object(dict{"aspectRatio": JsValue.toUnknown(max.contents->Option.getOr(1.))}),
        RescriptUi.web(
          Style.Array([
            RescriptUi.transitionTransform,
            Style.Object(dict{"transitionDuration": JsValue.toUnknown("200ms")}),
            pressed
              ? Style.Object(dict{"transform": JsValue.toUnknown([{"scale": 0.99}])})
              : Style.False,
          ]),
        ),
      ])}
    >
      {contents}
    </Pressable>
  } else {
    <Constrained
      fullBleed={crop === #square}
      aspectRatio={constrained.contents->Option.getOr(1.)}
      showPlaceholder=false
    >
      <Pressable
        onPress={() =>
          switch onPress {
          | Nullable.Value(callback) => callback(containerRef, fetchedDimsRef.current)
          | _ => ()
          }}
        onLongPress
        onPressIn
        accessibilityLabel={image.alt}
        accessibilityHint={translate(Lingui.msg({message: "Views full image"}))}
        accessibilityRole=#button
        android_ripple={{
          color: RescriptUi.alpha(RescriptUi.backgroundColor(theme.atoms.bg), 0.2),
          foreground: true,
        }}
        style={({pressed}) => Style.Array([
          RescriptUi.hFull,
          RescriptUi.roundedMd,
          RescriptUi.overflowHidden,
          RescriptUi.web(
            Style.Array([
              RescriptUi.transitionTransform,
              Style.Object(dict{"transitionDuration": JsValue.toUnknown("200ms")}),
              pressed
                ? Style.Object(dict{"transform": JsValue.toUnknown([{"scale": 0.99}])})
                : Style.False,
            ]),
          ),
        ])}
      >
        {contents}
      </Pressable>
    </Constrained>
  }
})

let make = \"AutoSizedImage"
