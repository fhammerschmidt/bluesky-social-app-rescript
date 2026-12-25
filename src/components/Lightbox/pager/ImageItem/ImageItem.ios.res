/*
 * Copyright (c) JOB TODAY S.A. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
module Animated = Bindings.Reanimated
module Gesture = Bindings.GestureHandler
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type props = LightboxTypes.itemProps

let maxOriginalImageZoom = 2.
let minScreenZoom = 2.
type styles = {loading: Style.t, image: Style.t}

let styles: styles = Bindings.NativeApi.StyleSheet.create({
  loading: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "top": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
      "bottom": JsValue.toUnknown(0),
    },
  ),
  image: Style.Object(dict{"flex": JsValue.toUnknown(1)}),
})

let getZoomRectAfterDoubleTap =
  @directive("'worklet'") (
    imageAspect: Nullable.t<float>,
    touchX,
    touchY,
    screenSize: Bindings.NativeSafeArea.frame,
  ): Bindings.NativeSafeArea.frame => {
    switch imageAspect->Nullable.toOption {
    | Some(imageAspect) if JsValue.isTruthy(imageAspect) =>
      // Zoom enough to remove black bars; the native ScrollView enforces the maximum.
      let screenAspect = screenSize.width / screenSize.height
      let zoom = Math.maxMany([
        imageAspect / screenAspect,
        screenAspect / imageAspect,
        minScreenZoom,
      ])
      let rectWidth = screenSize.width / zoom
      let rectHeight = screenSize.height / zoom
      // Exclude the black bars from the safe area of the candidate zoom rectangle.
      let minX = ref(0.)
      let minY = ref(0.)
      let maxX = ref(screenSize.width - rectWidth)
      let maxY = ref(screenSize.height - rectHeight)
      if imageAspect >= screenAspect {
        let renderedHeight = screenSize.width / imageAspect
        let horizontalBarHeight = (screenSize.height - renderedHeight) / 2.
        minY := minY.contents + horizontalBarHeight
        maxY := maxY.contents - horizontalBarHeight
      } else {
        let renderedWidth = screenSize.height * imageAspect
        let verticalBarWidth = (screenSize.width - renderedWidth) / 2.
        minX := minX.contents + verticalBarWidth
        maxX := maxX.contents - verticalBarWidth
      }
      let rectX = if maxX.contents >= minX.contents {
        Math.max(Math.min(touchX - touchX / zoom, maxX.contents), minX.contents)
      } else {
        screenSize.width / 2. - rectWidth / 2.
      }
      let rectY = if maxY.contents >= minY.contents {
        Math.max(Math.min(touchY - touchY / zoom, maxY.contents), minY.contents)
      } else {
        screenSize.height / 2. - rectHeight / 2.
      }
      {x: rectX, y: rectY, height: rectHeight, width: rectWidth}
    | _ => {x: 0., y: 0., width: screenSize.width, height: screenSize.height}
    }
  }

module Content = {
  let \"ImageItemContent" = React.component((
    {
      imageSrc,
      onTap,
      onZoom,
      onLoad,
      showControls,
      measureSafeArea,
      imageAspect,
      imageDimensions,
      dismissSwipePan,
      transforms,
    }: props,
  ) => {
    let scrollViewRef = Animated.useAnimatedScrollCallback()
    let scrollEdgeRef = Bindings.ExpoScrollEdgeEffect.useScrollEdgeEffectRef()
    let topInset = Bindings.NativeSafeArea.useInsets().top
    let (scaled, setScaled) = Bindings.ReactState.useBoolState(false)
    let isDragging = Animated.useSharedValue(false)
    let screenSizeDelayedForJSThreadOnly = Bindings.NativeSafeArea.useFrame()
    let maxZoomScale = Math.max(
      minScreenZoom,
      switch imageDimensions->Nullable.toOption {
      | Some(dims) => dims.width / screenSizeDelayedForJSThreadOnly.width * maxOriginalImageZoom
      | None => 1.
      },
    )
    let handleZoom = nextIsScaled => {
      onZoom(nextIsScaled)
      setScaled(nextIsScaled)
    }
    let scrollHandler = Animated.useAnimatedZoomScrollHandler({
      onScroll: @directive("'worklet'") e => {
        let nextIsScaled = e.zoomScale->Nullable.toOption->Option.getOr(1.) > 1.
        if scaled !== nextIsScaled {
          Animated.scheduleOnRNBool(handleZoom, nextIsScaled)
        }
      },
      onBeginDrag: @directive("'worklet'") () => isDragging->Animated.setValue(true),
      onEndDrag: @directive("'worklet'") () => isDragging->Animated.setValue(false),
    })
    // Match the original React Compiler memo identities: RNGH re-registers
    // native gesture configs on identity changes and React reattaches changed refs.
    let zoomTo = React.useCallback1((nextZoomRect: Bindings.NativeSafeArea.frame) => {
      scrollViewRef
      ->Animated.scrollCallbackCurrent
      ->Option.flatMap(Animated.getScrollResponder)
      ->Option.forEach(
        responder =>
          responder->Animated.scrollResponderZoomTo({
            x: nextZoomRect.x,
            y: nextZoomRect.y,
            width: nextZoomRect.width,
            height: nextZoomRect.height,
            animated: true,
          }),
      )
    }, [scrollViewRef])
    let singleTapConfig = React.useMemo1((): Gesture.tapConfig => {
      onDeactivate: @directive("'worklet'") _ => Animated.scheduleOnRN(onTap),
    }, [onTap])
    let singleTap = Gesture.useTapGesture(singleTapConfig)
    let doubleTapConfig = React.useMemo4((): Gesture.tapConfig => {
      numberOfTaps: 2.,
      onDeactivate: @directive("'worklet'") e => {
        let screenSize = measureSafeArea()
        let nextZoomRect = if !scaled {
          getZoomRectAfterDoubleTap(imageAspect, e.absoluteX, e.absoluteY, screenSize)
        } else {
          {x: 0., y: 0., width: screenSize.width, height: screenSize.height}
        }
        Animated.scheduleOnRN1(zoomTo, nextZoomRect)
      },
    }, (imageAspect, measureSafeArea, scaled, zoomTo))
    let doubleTap = Gesture.useTapGesture(doubleTapConfig)
    let composedGesture = Gesture.useExclusivePanTaps(dismissSwipePan, doubleTap, singleTap)
    let containerStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let {scaleAndMoveTransform, isHidden} = transforms->Animated.getDerived
      Style.Object(
        dict{
          "flex": JsValue.toUnknown(1),
          "transform": JsValue.toUnknown(scaleAndMoveTransform),
          "opacity": JsValue.toUnknown(isHidden ? 0 : 1),
        },
      )
    })
    let imageCropStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let screenSize = measureSafeArea()
      let {cropFrameTransform, borderRadius} = transforms->Animated.getDerived
      Style.Object(
        dict{
          "overflow": JsValue.toUnknown("hidden"),
          "transform": JsValue.toUnknown(cropFrameTransform),
          "borderRadius": JsValue.toUnknown(borderRadius),
          "width": JsValue.toUnknown(screenSize.width),
          "maxHeight": JsValue.toUnknown(screenSize.height),
          "alignSelf": JsValue.toUnknown("center"),
        },
      )
    })
    let imageStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let {cropContentTransform} = transforms->Animated.getDerived
      Style.Object(
        dict{
          "transform": JsValue.toUnknown(cropContentTransform),
          "width": JsValue.toUnknown("100%"),
        },
      )
    })
    // When the aspect ratio is initially unknown, these layout props change
    // after mount via a React render rather than the UI-thread animated style.
    let imageLayoutStyle = Style.Object(
      dict{
        "aspectRatio": JsValue.toUnknown(imageAspect->Nullable.toOption->Option.getOr(1.)),
        "opacity": JsValue.toUnknown(typeof(imageAspect) === #undefined ? 0 : 1),
      },
    )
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
    let scrollViewProps: Animated.ZoomScrollView.animatedProps = Animated.useAnimatedProps(
      @directive("'worklet'") () => {
        // Avoid bouncing at resting scale so the lightbox can be swiped away.
        Animated.ZoomScrollView.bounces: scaled || isDragging->Animated.value,
      },
    )
    let mergedRef = React.useMemo2(
      () => ReactRefInterop.mergeRefs([Bindings.ReactRef.Callback(scrollViewRef), scrollEdgeRef]),
      (scrollViewRef, scrollEdgeRef),
    )
    <>
      <Gesture.ComposedDetector gesture=composedGesture>
        <Animated.ZoomScrollView
          ref=mergedRef
          pinchGestureEnabled=true
          showsHorizontalScrollIndicator=false
          showsVerticalScrollIndicator=false
          maximumZoomScale=maxZoomScale
          onScroll=scrollHandler
          style=containerStyle
          animatedProps=scrollViewProps
          centerContent=true
        >
          {showLoader
            ? <Bindings.NativeControls.SmallSpinner size=#small color="#FFF" style=styles.loading />
            : Bindings.ReactElements.falseNode}
          <Animated.StyledView style={Style.Array([imageCropStyle, imageLayoutStyle])}>
            <Animated.StyledView style={Style.Array([imageStyle, imageLayoutStyle])}>
              <Bindings.ExpoImage.ZoomImage
                contentFit=#contain
                source={{uri: imageSrc.uri}}
                placeholderContentFit=#contain
                placeholder={{uri: imageSrc.thumbUri}}
                style={Style.Object(
                  dict{
                    "flex": JsValue.toUnknown(1),
                    "borderRadius": JsValue.toUnknown(borderRadius),
                  },
                )}
                accessibilityLabel=imageSrc.alt
                accessibilityHint=""
                enableLiveTextInteraction={showControls && !scaled}
                allowDownscaling={!scaled}
                accessibilityIgnoresInvertColors=true
                onLoad={hasLoaded
                  ? None
                  : Some(
                      e => {
                        setHasLoaded(true)
                        onLoad({width: e.source.width, height: e.source.height})
                      },
                    )}
                cachePolicy=#memory
                useAppleWebpCodec=true
              />
            </Animated.StyledView>
          </Animated.StyledView>
        </Animated.ZoomScrollView>
      </Gesture.ComposedDetector>
      {RescriptUi.isLiquidGlass
        ? <Bindings.ExpoScrollEdgeEffect
            edge=#top
            effect={showControls ? #soft : #hidden}
            pointerEvents=#none
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              Style.Object(dict{"height": JsValue.toUnknown(topInset)}),
            ])}
          />
        : Bindings.ReactElements.falseNode}
    </>
  })

  let make = \"ImageItemContent"
}

let \"ImageItem" = React.component((props: props) =>
  <Bindings.ExpoScrollEdgeEffect.Provider>
    {React.jsx(Content.make, props)}
  </Bindings.ExpoScrollEdgeEffect.Provider>
)

let make = React.memo(\"ImageItem")
