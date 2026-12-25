module Animated = Bindings.Reanimated
module Gesture = Bindings.GestureHandler
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type props = LightboxTypes.itemProps
let minScreenZoom = 2.
let maxOriginalImageZoom = 2.

// Worklets must retain first-class references at the JS serialization boundary.
// The ordinary cross-module optimizer folds aliases back into namespace calls.
// These are the existing matrix worklets, not replacement JS implementations.
type matrix = LightboxTransforms.matrix
type position = LightboxTransforms.position
type createFn = unit => matrix
type readFn = matrix => (float, float, float)
type panFn = (matrix, position) => unknown
type pinchFn = (matrix, float, position, position) => unknown
type transformFn = (matrix, matrix) => unknown
type roundFn = matrix => unknown

@module("../lightboxTransforms.res.js") external createTransform: createFn = "createTransform"
@module("../lightboxTransforms.res.js") external readTransform: readFn = "readTransform"
@module("../lightboxTransforms.res.js") external prependPan: panFn = "prependPan"
@module("../lightboxTransforms.res.js") external prependPinch: pinchFn = "prependPinch"
@module("../lightboxTransforms.res.js") external prependTransform: transformFn = "prependTransform"
@module("../lightboxTransforms.res.js") external applyRounding: roundFn = "applyRounding"

// The mutation functions return native undefined. Keep an unknown return at
// the first-class FFI boundary to avoid the pinned compiler's unit alias issue.
let withSpring = Animated.withSpringAnimatableValue
let springDefaults = Animated.springDefaults
let initialTransform = createTransform()

type styles = {container: Style.t, loading: Style.t}

let styles: styles = Bindings.NativeApi.StyleSheet.create({
  container: Style.Object(
    dict{
      "height": JsValue.toUnknown("100%"),
      "overflow": JsValue.toUnknown("hidden"),
      "justifyContent": JsValue.toUnknown("center"),
    },
  ),
  loading: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
      "top": JsValue.toUnknown(0),
      "bottom": JsValue.toUnknown(0),
      "justifyContent": JsValue.toUnknown("center"),
    },
  ),
})

let getScaledDimensions =
  @directive("'worklet'") (
    imageAspect: float,
    scale: float,
    screenSize: Bindings.NativeSafeArea.frame,
  ): MediaUtil.dimensions => {
    let screenAspect = screenSize.width / screenSize.height
    if imageAspect > screenAspect {
      {width: scale * screenSize.width, height: scale * screenSize.width / imageAspect}
    } else {
      {width: scale * screenSize.height * imageAspect, height: scale * screenSize.height}
    }
  }

let clampTranslation =
  @directive("'worklet'") (value: float, scaledSize: float, screenSize: float) => {
    let panDistance = Math.max(0., (scaledSize - screenSize) / 2.)
    Math.min(Math.max(-panDistance, value), panDistance)
  }

let withClampedSpring =
  @directive("'worklet'") value =>
    withSpring(value, dict{...springDefaults, "overshootClamping": JsValue.toUnknown(true)})

let \"ImageItem" = React.component((
  {
    imageSrc,
    onTap,
    onZoom,
    onLoad,
    isScrollViewBeingDragged,
    measureSafeArea,
    imageAspect,
    imageDimensions,
    dismissSwipePan,
    transforms,
  }: props,
) => {
  let (isScaled, setIsScaled) = Bindings.ReactState.useBoolState(false)
  let committedTransform = Animated.useSharedValue(initialTransform)
  let panTranslation = Animated.useSharedValue({LightboxTransforms.x: 0., y: 0.})
  let pinchOrigin = Animated.useSharedValue({LightboxTransforms.x: 0., y: 0.})
  let pinchScale = Animated.useSharedValue(1.)
  let pinchTranslation = Animated.useSharedValue({LightboxTransforms.x: 0., y: 0.})
  let containerRef = Animated.useViewAnimatedRef()

  // Keep reads of animated values inside the worklet. JS state observes zoom
  // transitions, not every frame of the in-progress gesture.
  let handleZoom = nextIsScaled => {
    setIsScaled(nextIsScaled)
    onZoom(nextIsScaled)
  }
  Animated.useReactionWithPrevious(
    @directive("'worklet'") () => {
      if pinchScale->Animated.get !== 1. {
        true
      } else {
        let (_, _, committedScale) = readTransform(committedTransform->Animated.get)
        committedScale !== 1.
      }
    },
    @directive("'worklet'") (nextIsScaled, prevIsScaled) => {
      if Null.Value(nextIsScaled) !== prevIsScaled {
        Animated.scheduleOnRNBool(handleZoom, nextIsScaled)
      }
    },
  )

  // Android bumps against edges rather than overscrolling while pinching/panning.
  let getExtraTranslationToStayInBounds =
    @directive("'worklet'") (candidateTransform, screenSize: Bindings.NativeSafeArea.frame) => {
      switch imageAspect->Nullable.toOption {
      | Some(imageAspect) if JsValue.isTruthy(imageAspect) =>
        let (nextTranslateX, nextTranslateY, nextScale) = readTransform(candidateTransform)
        let scaledDimensions = getScaledDimensions(imageAspect, nextScale, screenSize)
        let clampedTranslateX = clampTranslation(
          nextTranslateX,
          scaledDimensions.width,
          screenSize.width,
        )
        let clampedTranslateY = clampTranslation(
          nextTranslateY,
          scaledDimensions.height,
          screenSize.height,
        )
        (clampedTranslateX - nextTranslateX, clampedTranslateY - nextTranslateY)
      | _ => (0., 0.)
      }
    }

  // Keep the native gesture type stable while the parent pager is being dragged.
  let enabled = !isScrollViewBeingDragged
  let pinch = Gesture.usePinchGesture({
    enabled,
    onActivate: @directive("'worklet'") e => {
      let screenSize = measureSafeArea()
      pinchOrigin->Animated.set({
        x: e.focalX - screenSize.width / 2.,
        y: e.focalY - screenSize.height / 2.,
      })
    },
    onUpdate: @directive("'worklet'") e => {
      let screenSize = measureSafeArea()
      switch imageDimensions->Nullable.toOption {
      | None => ()
      | Some(imageDimensions) =>
        let (_, _, committedScale) = readTransform(committedTransform->Animated.get)
        let maxCommittedScale = Math.max(
          minScreenZoom,
          imageDimensions.width / screenSize.width * maxOriginalImageZoom,
        )
        let minPinchScale = 1. / committedScale
        let maxPinchScale = maxCommittedScale / committedScale
        let nextPinchScale = Math.min(Math.max(minPinchScale, e.scale), maxPinchScale)
        pinchScale->Animated.set(nextPinchScale)
        let t = createTransform()
        prependPan(t, panTranslation->Animated.get)->ignore
        prependPinch(
          t,
          nextPinchScale,
          pinchOrigin->Animated.get,
          pinchTranslation->Animated.get,
        )->ignore
        prependTransform(t, committedTransform->Animated.get)->ignore
        let (dx, dy) = getExtraTranslationToStayInBounds(t, screenSize)
        if dx !== 0. || dy !== 0. {
          let pt = pinchTranslation->Animated.get
          pinchTranslation->Animated.set({x: pt.x + dx, y: pt.y + dy})
        }
      }
    },
    onDeactivate: @directive("'worklet'") () => {
      // Commit only this gesture, then reset its transient state.
      let t = createTransform()
      prependPinch(
        t,
        pinchScale->Animated.get,
        pinchOrigin->Animated.get,
        pinchTranslation->Animated.get,
      )->ignore
      prependTransform(t, committedTransform->Animated.get)->ignore
      applyRounding(t)->ignore
      committedTransform->Animated.set(t)
      pinchScale->Animated.set(1.)
      pinchOrigin->Animated.set({x: 0., y: 0.})
      pinchTranslation->Animated.set({x: 0., y: 0.})
    },
  })

  let pan = Gesture.useMultiPanGesture({
    enabled,
    averageTouches: true,
    // An initial two-finger pinch can become a pan as soon as it zooms in.
    minPointers: isScaled ? 1. : 2.,
    onUpdate: @directive("'worklet'") e => {
      let screenSize = measureSafeArea()
      switch imageDimensions->Nullable.toOption {
      | None => ()
      | Some(_) =>
        let nextPanTranslation: LightboxTransforms.position = {x: e.translationX, y: e.translationY}
        let t = createTransform()
        prependPan(t, nextPanTranslation)->ignore
        prependPinch(
          t,
          pinchScale->Animated.get,
          pinchOrigin->Animated.get,
          pinchTranslation->Animated.get,
        )->ignore
        prependTransform(t, committedTransform->Animated.get)->ignore
        let (dx, dy) = getExtraTranslationToStayInBounds(t, screenSize)
        // The intermediate candidate hasn't escaped, so commit the corrected value.
        panTranslation->Animated.set({x: nextPanTranslation.x + dx, y: nextPanTranslation.y + dy})
      }
    },
    onDeactivate: @directive("'worklet'") () => {
      let t = createTransform()
      prependPan(t, panTranslation->Animated.get)->ignore
      prependTransform(t, committedTransform->Animated.get)->ignore
      applyRounding(t)->ignore
      committedTransform->Animated.set(t)
      panTranslation->Animated.set({x: 0., y: 0.})
    },
  })

  let singleTap = Gesture.useTapGesture({
    enabled,
    onDeactivate: @directive("'worklet'") _ => Animated.scheduleOnRN(onTap),
  })
  let doubleTap = Gesture.useTapGesture({
    enabled,
    numberOfTaps: 2.,
    onDeactivate: @directive("'worklet'") e => {
      let screenSize = measureSafeArea()
      switch (imageDimensions->Nullable.toOption, imageAspect->Nullable.toOption) {
      | (Some(imageDimensions), Some(imageAspect)) if JsValue.isTruthy(imageAspect) =>
        let (_, _, committedScale) = readTransform(committedTransform->Animated.get)
        if committedScale !== 1. {
          let t = createTransform()
          committedTransform->Animated.set(withClampedSpring(t))
        } else {
          // Remove black bars without zooming so much that the image gets blurry.
          let screenAspect = screenSize.width / screenSize.height
          let candidateScale = Math.maxMany([
            imageAspect / screenAspect,
            screenAspect / imageAspect,
            minScreenZoom,
          ])
          let maxScale = Math.max(
            minScreenZoom,
            imageDimensions.width / screenSize.width * maxOriginalImageZoom,
          )
          let scale = Math.min(candidateScale, maxScale)
          let candidateTransform = createTransform()
          let origin: LightboxTransforms.position = {
            x: e.absoluteX - screenSize.width / 2.,
            y: e.absoluteY - screenSize.height / 2.,
          }
          prependPinch(candidateTransform, scale, origin, {x: 0., y: 0.})->ignore
          let (dx, dy) = getExtraTranslationToStayInBounds(candidateTransform, screenSize)
          let finalTransform = createTransform()
          prependPinch(finalTransform, scale, origin, {x: dx, y: dy})->ignore
          committedTransform->Animated.set(withClampedSpring(finalTransform))
        }
      | _ => ()
      }
    },
  })
  let pinchAndPan = Gesture.usePinchAndPan(pinch, pan)
  let composedGesture = Gesture.useExclusivePanAndTaps(
    dismissSwipePan,
    pinchAndPan,
    doubleTap,
    singleTap,
  )

  let containerStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let {scaleAndMoveTransform, isHidden} = transforms->Animated.getDerived
    // Matrix multiplication applies the in-progress adjustments in reverse order.
    let t = createTransform()
    prependPan(t, panTranslation->Animated.get)->ignore
    prependPinch(
      t,
      pinchScale->Animated.get,
      pinchOrigin->Animated.get,
      pinchTranslation->Animated.get,
    )->ignore
    prependTransform(t, committedTransform->Animated.get)->ignore
    let (translateX, translateY, scale) = readTransform(t)
    let manipulationTransform = [
      dict{"translateX": translateX},
      dict{"translateY": translateY},
      dict{"scale": scale},
    ]
    let screenSize = measureSafeArea()
    Style.Object(
      dict{
        "opacity": JsValue.toUnknown(isHidden ? 0 : 1),
        "transform": JsValue.toUnknown(scaleAndMoveTransform->Array.concat(manipulationTransform)),
        "width": JsValue.toUnknown(screenSize.width),
        "maxHeight": JsValue.toUnknown(screenSize.height),
        "alignSelf": JsValue.toUnknown("center"),
        "aspectRatio": JsValue.toUnknown(imageAspect->Nullable.toOption->Option.getOr(1.)),
      },
    )
  })
  let imageCropStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let {cropFrameTransform, borderRadius} = transforms->Animated.getDerived
    Style.Object(
      dict{
        "flex": JsValue.toUnknown(1),
        "overflow": JsValue.toUnknown("hidden"),
        "transform": JsValue.toUnknown(cropFrameTransform),
        "borderRadius": JsValue.toUnknown(borderRadius),
      },
    )
  })
  let imageStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let {cropContentTransform} = transforms->Animated.getDerived
    Style.Object(
      dict{
        "flex": JsValue.toUnknown(1),
        "transform": JsValue.toUnknown(cropContentTransform),
        "opacity": JsValue.toUnknown(typeof(imageAspect) === #undefined ? 0 : 1),
      },
    )
  })
  let (showLoader, setShowLoader) = Bindings.ReactState.useBoolState(false)
  let (hasLoaded, setHasLoaded) = Bindings.ReactState.useBoolState(false)
  Animated.useReactionWithPrevious(
    @directive("'worklet'") () => (transforms->Animated.getDerived).isResting && !hasLoaded,
    @directive("'worklet'") (show, prevShow) => {
      if !JsValue.isTruthy(prevShow) && show {
        Animated.scheduleOnRNBool(setShowLoader, true)
      } else if JsValue.isTruthy(prevShow) && !show {
        Animated.scheduleOnRNBool(setShowLoader, false)
      }
    },
  )
  let borderRadius = switch imageSrc.type_ {
  | #"circle-avi" => 1e5
  | #"rect-avi" => 20.
  | _ => 0.
  }
  <Gesture.ComposedDetector gesture=composedGesture>
    <Animated.HardwareRefView
      ref=containerRef style={Style.Array([styles.container])} renderToHardwareTextureAndroid=true
    >
      <Animated.StyledView style=containerStyle>
        {showLoader
          ? <Bindings.NativeControls.SmallSpinner size=#small color="#FFF" style=styles.loading />
          : Bindings.ReactElements.falseNode}
        <Animated.StyledView style=imageCropStyle>
          <Animated.StyledView style=imageStyle>
            <Bindings.ExpoImage.ZoomImage
              contentFit=#contain
              source={{uri: imageSrc.uri}}
              placeholderContentFit=#contain
              placeholder={{uri: imageSrc.thumbUri}}
              accessibilityLabel=imageSrc.alt
              onLoad={hasLoaded
                ? None
                : Some(
                    e => {
                      setHasLoaded(true)
                      onLoad({width: e.source.width, height: e.source.height})
                    },
                  )}
              style={Style.Object(
                dict{"flex": JsValue.toUnknown(1), "borderRadius": JsValue.toUnknown(borderRadius)},
              )}
              accessibilityHint=""
              accessibilityIgnoresInvertColors=true
              allowDownscaling={!isScaled}
              cachePolicy=#"memory-disk"
            />
          </Animated.StyledView>
        </Animated.StyledView>
      </Animated.StyledView>
    </Animated.HardwareRefView>
  </Gesture.ComposedDetector>
})

let make = React.memo(\"ImageItem")
