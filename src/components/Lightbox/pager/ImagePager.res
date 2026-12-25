/*
 * Copyright (c) JOB TODAY S.A. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
// Original code copied and simplified from https://github.com/jobtoday/react-native-image-viewing
module Animated = Bindings.Reanimated
module Gesture = Bindings.GestureHandler
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module SystemUi = Bindings.NativeSystemUi
module IntUpdate = Bindings.ReactState.IntUpdate
module BoolUpdate = Bindings.ReactState.BoolUpdate

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isIpad: bool = "IS_IPAD"

@module("#/alf/util/systemUI")
external setSystemUITheme: ([#theme | #lightbox], RescriptUi.theme) => unit = "setSystemUITheme"

type orientation = [#portrait | #landscape]

type props = {
  lightbox: Null.t<LightboxTypes.lightbox>,
  onRequestClose: unit => unit,
  onPressSave: string => unit,
  onPressShare: string => unit,
}

type imagePlacement = {translateX: float, translateY: float, scale: float, borderRadius: float}
type spring = {mass: float, damping: float, stiffness: float}
type thumbRects = Animated.sharedValue<dict<Null.t<Animated.measuredDimensions>>>

let portraitUp = SystemUi.Orientation.portraitUp
let isPortraitLocked = isIos && !isIpad
let pixelRatio = Bindings.NativeApi.pixelRatio()
// Capture the platform-specific numeric factor rather than the app env namespace.
let backdropOpacityFactor = isIos ? 100. : 50.
let atRest = {translateX: 0., translateY: 0., scale: 1., borderRadius: 0.}
let slowSpring = {mass: isIos ? 1.25 : 0.75, damping: 300., stiffness: 800.}
let fastSpring = {mass: isIos ? 1.25 : 0.75, damping: 150., stiffness: 900.}
let dismissDistance = 100.
let dismissVelocity = 200.
let dismissMinScale = 0.75
let dismissFollowX = 0.8
let dismissFollowY = 0.8

let dismissCancelSpring: Animated.motionSpringConfig = {
  stiffness: 700.,
  damping: 50.,
  mass: 1.,
  reduceMotion: Animated.reduceMotionNever,
}

// Capture the original native functions, never an entire module namespace.
let interpolate = Animated.interpolateValue
let withSpring = Animated.withClampedSpringValue
let withMotionSpring = Animated.withMotionSpringValue
let measure = Animated.measureRefValue
let measureFrame = Animated.measureFrameValue
let setNativeProps = Animated.setNativePropsValue
let unlockOrientation = SystemUi.Orientation.unlockValue
let lockOrientation = SystemUi.Orientation.lockValue

type styles = {
  screen: Style.t,
  screenHidden: Style.t,
  container: Style.t,
  backdrop: Style.t,
  controls: Style.t,
  pager: Style.t,
}

let styles: styles = Bindings.NativeApi.StyleSheet.create({
  screen: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "top": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "bottom": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
    },
  ),
  screenHidden: Style.Object(
    dict{
      "opacity": JsValue.toUnknown(0),
      "pointerEvents": JsValue.toUnknown("none"),
    },
  ),
  container: Style.Object(dict{"flex": JsValue.toUnknown(1)}),
  backdrop: Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown("#000"),
      "position": JsValue.toUnknown("absolute"),
      "top": JsValue.toUnknown(0),
      "bottom": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
    },
  ),
  controls: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "top": JsValue.toUnknown(0),
      "bottom": JsValue.toUnknown(0),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
      "gap": JsValue.toUnknown(20),
      "zIndex": JsValue.toUnknown(1),
      "pointerEvents": JsValue.toUnknown("box-none"),
    },
  ),
  pager: Style.Object(dict{"flex": JsValue.toUnknown(1)}),
})

let interpolatePx =
  @directive("'worklet'") (px, inputRange, outputRange) => {
    let value = interpolate(px, inputRange, outputRange)
    Math.round(value * pixelRatio) / pixelRatio
  }

let interpolateTransform =
  @directive("'worklet'") (
    progress: float,
    thumbnailDims: Animated.measuredDimensions,
    safeArea: Bindings.NativeSafeArea.frame,
    imageAspect: float,
    openTransform: imagePlacement,
    thumbBorderRadius: option<float>,
  ): LightboxTypes.transforms => {
    let thumbAspect = thumbnailDims.width / thumbnailDims.height
    let (uncroppedInitialWidth, uncroppedInitialHeight) = if imageAspect > thumbAspect {
      (thumbnailDims.height * imageAspect, thumbnailDims.height)
    } else {
      (thumbnailDims.width, thumbnailDims.width / imageAspect)
    }
    let safeAreaAspect = safeArea.width / safeArea.height
    let (finalWidth, finalHeight) = if safeAreaAspect > imageAspect {
      (safeArea.height * imageAspect, safeArea.height)
    } else {
      (safeArea.width, safeArea.width / imageAspect)
    }
    let initialScale = Math.min(
      uncroppedInitialWidth / finalWidth,
      uncroppedInitialHeight / finalHeight,
    )
    let croppedFinalWidth = thumbnailDims.width / initialScale
    let croppedFinalHeight = thumbnailDims.height / initialScale
    let screenCenterX = safeArea.width / 2.
    let screenCenterY = safeArea.height / 2.
    let thumbnailSafeAreaX = thumbnailDims.pageX - safeArea.x
    let thumbnailSafeAreaY = thumbnailDims.pageY - safeArea.y
    let thumbnailCenterX = thumbnailSafeAreaX + thumbnailDims.width / 2.
    let thumbnailCenterY = thumbnailSafeAreaY + thumbnailDims.height / 2.
    let initialTranslateX = thumbnailCenterX - screenCenterX
    let initialTranslateY = thumbnailCenterY - screenCenterY
    let scale = interpolate(progress, [0., 1.], [initialScale, openTransform.scale])
    let translateX = interpolatePx(
      progress,
      [0., 1.],
      [initialTranslateX, openTransform.translateX],
    )
    let translateY = interpolatePx(
      progress,
      [0., 1.],
      [initialTranslateY, openTransform.translateY],
    )
    let cropScaleX = interpolate(progress, [0., 1.], [croppedFinalWidth / finalWidth, 1.])
    let cropScaleY = interpolate(progress, [0., 1.], [croppedFinalHeight / finalHeight, 1.])
    // Interpolate the visible radius and undo the overall and crop-frame scales.
    let visualBorderRadius = interpolate(
      progress,
      [0., 1.],
      [thumbBorderRadius->Option.getOr(0.), openTransform.borderRadius],
    )
    let borderRadius = visualBorderRadius / (scale * cropScaleX)
    {
      isHidden: false,
      isResting: progress === 1.,
      scaleAndMoveTransform: [
        dict{"translateX": translateX},
        dict{"translateY": translateY},
        dict{"scale": scale},
      ],
      cropFrameTransform: [dict{"scaleX": cropScaleX}, dict{"scaleY": cropScaleY}],
      cropContentTransform: [dict{"scaleX": 1. / cropScaleX}, dict{"scaleY": 1. / cropScaleY}],
      borderRadius,
    }
  }

let getDismissSwipeProgress =
  @directive("'worklet'") (translateY: float, screenHeight: float) =>
    Math.min(Math.abs(translateY) / (screenHeight / 2.), 1.)

// UIScrollView-style overscroll curve, tapering to the limit.
// Define before its consumers: module-level Worklets capture function values eagerly.
let rubberBand =
  @directive("'worklet'") (distance: float, limit: float, coefficient: float) => {
    let magnitude = Math.abs(distance)
    let damped = (1. - 1. / (magnitude * coefficient / limit + 1.)) * limit
    Math.sign(distance) * damped
  }

let getDismissSwipeTransform =
  @directive("'worklet'") (
    translateX: float,
    translateY: float,
    screenSize: Bindings.NativeSafeArea.frame,
    thumbBorderRadius: option<float>,
  ): imagePlacement => {
    let progress = getDismissSwipeProgress(translateY, screenSize.height)
    let roundingProgress = Math.min(Math.abs(translateY) / dismissDistance, 1.)
    {
      translateX: rubberBand(translateX, screenSize.width / 2., dismissFollowX),
      translateY: rubberBand(translateY, screenSize.height, dismissFollowY),
      scale: 1. - (1. - dismissMinScale) * progress,
      borderRadius: thumbBorderRadius->Option.getOr(0.) * roundingProgress,
    }
  }

let setThumbHidden =
  @directive("'worklet'") (thumbRef: Nullable.t<Animated.animatedRef>, hidden) => {
    // A ref without a mounted shadow node crashes setNativeProps on the UI thread.
    switch thumbRef->Nullable.toOption {
    | Some(thumbRef) if JsValue.isTruthy(thumbRef->Animated.animatedRefShadowNode) =>
      setNativeProps(thumbRef, {"opacity": hidden ? 0. : 1.})->ignore
    | _ => ()
    }
  }

let withClampedSpring =
  @directive("'worklet'") (value, config: spring) =>
    withSpring(
      value,
      {
        mass: config.mass,
        damping: config.damping,
        stiffness: config.stiffness,
        overshootClamping: true,
      },
    )

// Start the spring on the second UI frame, in order, even after rapid reopen.
let animateOpenProgress =
  @directive("'worklet'") (openProgress: Animated.sharedValue<float>, to, isAnimated) =>
    Bindings.NativeView.requestAnimationFrame(() =>
      Bindings.NativeView.requestAnimationFrame(() =>
        openProgress->Animated.set(isAnimated ? withClampedSpring(to, slowSpring) : to)
      )->ignore
    )->ignore

let canAnimate = (lightbox: LightboxTypes.lightbox) => {
  if SystemUi.getIsReducedMotionEnabled() {
    false
  } else {
    let img = lightbox.images->Array.getUnsafe(lightbox.index)
    JsValue.isTruthy(img.thumbRect) &&
    (JsValue.isTruthy(img.dimensions) || JsValue.isTruthy(img.thumbDimensions))
  }
}

module LightboxImage = {
  type props = {
    imageSrc: LightboxTypes.imageSource,
    onRequestClose: unit => unit,
    onTap: unit => unit,
    onZoom: bool => unit,
    isScrollViewBeingDragged: bool,
    isScaled: bool,
    isActive: bool,
    isDismissing: Animated.sharedValue<bool>,
    showControls: bool,
    safeAreaRef: Animated.animatedRef,
    openProgress: Animated.sharedValue<float>,
    dismissSwipeTranslateX: Animated.sharedValue<float>,
    dismissSwipeTranslateY: Animated.sharedValue<float>,
    onDismissSwipe: unit => unit,
    thumbRects: thumbRects,
    imageIndex: int,
  }

  let \"LightboxImage" = React.component((
    {
      imageSrc,
      onTap,
      onZoom,
      onRequestClose,
      isScrollViewBeingDragged,
      isScaled,
      isDismissing,
      isActive,
      showControls,
      safeAreaRef,
      openProgress,
      dismissSwipeTranslateX,
      dismissSwipeTranslateY,
      onDismissSwipe,
      thumbRects,
      imageIndex,
    }: props,
  ) => {
    let (fetchedDims, setFetchedDims) = Bindings.ReactState.useNullStateValueSetter(Null.null)
    let dims = switch fetchedDims {
    | Null.Value(dims) => Nullable.make(dims)
    | Null =>
      switch imageSrc.dimensions {
      | Null.Value(dims) if typeof(dims) !== #undefined => Nullable.make(dims)
      | _ =>
        switch imageSrc.thumbDimensions {
        | Null.Value(dims) if typeof(dims) !== #undefined => Nullable.make(dims)
        | _ => Nullable.undefined
        }
      }
    }
    let imageAspect = switch dims->Nullable.toOption {
    | Some(dims) =>
      let aspect = dims.width / dims.height
      Float.isNaN(aspect) ? Nullable.undefined : Nullable.make(aspect)
    | None => Nullable.undefined
    }
    let {
      width: widthDelayedForJSThreadOnly,
      height: heightDelayedForJSThreadOnly,
    } = Bindings.NativeDimensions.useWindowDimensions()
    let measureSafeArea = React.useCallback3(@directive("'worklet'") () => {
      switch measureFrame(safeAreaRef)->Nullable.toOption {
      | Some(safeArea) => safeArea
      | None =>
        if Animated.inWorklet {
          Console.error("Expected to always be able to measure safe area.")
        }
        {
          Bindings.NativeSafeArea.x: 0.,
          y: 0.,
          width: widthDelayedForJSThreadOnly,
          height: heightDelayedForJSThreadOnly,
        }
      }
    }, (safeAreaRef, heightDelayedForJSThreadOnly, widthDelayedForJSThreadOnly))
    let thumbRectJS = imageSrc.thumbRect
    let thumbBorderRadius = imageSrc.thumbBorderRadius
    let transforms = Animated.useDerivedValue(@directive(
      "'worklet'"
    ) (): LightboxTypes.transforms => {
      let safeArea = measureSafeArea()
      let openProgressValue = openProgress->Animated.get
      if openProgressValue === 0. {
        {
          isHidden: true,
          isResting: false,
          borderRadius: 0.,
          scaleAndMoveTransform: [],
          cropFrameTransform: [],
          cropContentTransform: [],
        }
      } else {
        let dismissTransform = isActive
          ? getDismissSwipeTransform(
              dismissSwipeTranslateX->Animated.get,
              dismissSwipeTranslateY->Animated.get,
              safeArea,
              thumbBorderRadius,
            )
          : atRest
        let thumbRect = if isActive && JsValue.isTruthy(imageAspect) && openProgressValue < 1. {
          if Animated.inWorklet {
            thumbRects->Animated.get->Bindings.JsObject.getNullableNumeric(imageIndex)
          } else {
            switch thumbRectJS {
            | Null.Value(rect) => Nullable.make(rect)
            | Null => Nullable.null
            }
          }
        } else {
          Nullable.undefined
        }
        switch (thumbRect->Nullable.toOption, imageAspect->Nullable.toOption) {
        | (Some(thumbRect), Some(imageAspect)) =>
          interpolateTransform(
            openProgressValue,
            thumbRect,
            safeArea,
            imageAspect,
            dismissTransform,
            thumbBorderRadius,
          )
        | _ => {
            isHidden: false,
            isResting: dismissTransform.translateX === 0. && dismissTransform.translateY === 0.,
            borderRadius: dismissTransform.borderRadius / dismissTransform.scale,
            scaleAndMoveTransform: [
              dict{"translateX": dismissTransform.translateX},
              dict{"translateY": dismissTransform.translateY},
              dict{"scale": dismissTransform.scale},
            ],
            cropFrameTransform: [],
            cropContentTransform: [],
          }
        }
      }
    })
    let dismissSwipePan = Gesture.useDismissPanGesture({
      enabled: isActive && !isScaled && !isScrollViewBeingDragged,
      activeOffsetY: [-10., 10.],
      failOffsetX: [-10., 10.],
      maxPointers: 1.,
      onUpdate: @directive("'worklet'") e => {
        if openProgress->Animated.get === 1. && !(isDismissing->Animated.get) {
          dismissSwipeTranslateX->Animated.set(e.translationX)
          dismissSwipeTranslateY->Animated.set(e.translationY)
        }
      },
      onDeactivate: @directive("'worklet'") e => {
        if openProgress->Animated.get === 1. && !(isDismissing->Animated.get) {
          let shouldDismiss =
            Math.abs(e.velocityY) > dismissVelocity
              ? e.velocityY * e.translationY >= 0.
              : Math.abs(e.translationY) > dismissDistance
          if shouldDismiss {
            isDismissing->Animated.set(true)
            onDismissSwipe()
          } else {
            dismissSwipeTranslateX->Animated.set(withMotionSpring(0., dismissCancelSpring))
            dismissSwipeTranslateY->Animated.set(withMotionSpring(0., dismissCancelSpring))
          }
        }
      },
    })
    <ImageItem
      imageSrc
      onTap
      onZoom
      onRequestClose
      onLoad=setFetchedDims
      isScrollViewBeingDragged
      showControls
      measureSafeArea
      imageAspect
      imageDimensions=dims
      dismissSwipePan
      transforms
    />
  })

  let make = \"LightboxImage"
}

module ImageView = {
  type props = {
    lightbox: LightboxTypes.lightbox,
    imageIndex: int,
    setImageIndex: IntUpdate.update => unit,
    orientation: orientation,
    onRequestClose: unit => unit,
    onPressSave: string => unit,
    onPressShare: string => unit,
    safeAreaRef: Animated.animatedRef,
    openProgress: Animated.sharedValue<float>,
    thumbRects: thumbRects,
  }

  let \"ImageView" = React.component((
    {
      lightbox,
      imageIndex,
      setImageIndex,
      orientation,
      onRequestClose,
      onPressSave,
      onPressShare,
      safeAreaRef,
      openProgress,
      thumbRects,
    }: props,
  ) => {
    let {images, metricsContext, onIndexChange} = lightbox
    // Capture at mount so rotating/remounting opens on the preserved index.
    let (initialImageIndex, _) = Bindings.ReactState.useIntState(imageIndex)
    let ax = PostUi.useAnalytics()
    let isAnimated = React.useMemo1(() => canAnimate(lightbox), [lightbox])
    let (isScaled, setIsScaled) = Bindings.ReactState.useBoolState(false)
    let (isDragging, setIsDragging) = Bindings.ReactState.useBoolState(false)
    let (showControls, setShowControls) = BoolUpdate.useState(true)
    let (isAltExpanded, setIsAltExpanded) = BoolUpdate.useState(false)
    let dismissSwipeTranslateX = Animated.useSharedValue(0.)
    let dismissSwipeTranslateY = Animated.useSharedValue(0.)
    let isDismissing = Animated.useSharedValue(false)
    let (isDismissSwiping, setIsDismissSwiping) = Bindings.ReactState.useBoolState(false)

    // Hide the native live-text button while dismissing the image.
    Animated.useReactionWithPrevious(
      @directive("'worklet'") () => dismissSwipeTranslateY->Animated.get !== 0.,
      @directive("'worklet'") (isSwiping, wasSwiping) => {
        if isSwiping !== JsValue.isTruthy(wasSwiping) {
          Animated.scheduleOnRNBool(setIsDismissSwiping, isSwiping)
        }
      },
    )
    let containerStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      if openProgress->Animated.get < 1. {
        Style.Object(
          dict{
            "pointerEvents": JsValue.toUnknown("none"),
            "opacity": JsValue.toUnknown(isAnimated ? 1 : 0),
          },
        )
      } else if isDismissing->Animated.get {
        Style.Object(
          dict{"pointerEvents": JsValue.toUnknown("none"), "opacity": JsValue.toUnknown(1)},
        )
      } else {
        Style.Object(
          dict{"pointerEvents": JsValue.toUnknown("auto"), "opacity": JsValue.toUnknown(1)},
        )
      }
    })
    let hidesAppBehind = isPortraitLocked && orientation === #landscape
    let backdropStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let opacity = ref(1.)
      switch measureFrame(safeAreaRef)->Nullable.toOption {
      | Some(screenSize) if !hidesAppBehind =>
        opacity :=
          opacity.contents -
          getDismissSwipeProgress(dismissSwipeTranslateY->Animated.get, screenSize.height)
      | _ => ()
      }
      let openProgressValue = openProgress->Animated.get
      if openProgressValue < 1. {
        // Fade out from wherever the swipe left the image.
        opacity := opacity.contents * Math.sqrt(openProgressValue)
      }
      let factor = backdropOpacityFactor
      Style.Object(
        dict{"opacity": JsValue.toUnknown(Math.round(opacity.contents * factor) / factor)},
      )
    })
    let animatedHeaderStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let show = showControls && dismissSwipeTranslateY->Animated.get === 0.
      Style.Object(
        dict{
          "pointerEvents": JsValue.toUnknown(show ? "box-none" : "none"),
          "opacity": JsValue.toUnknown(
            withClampedSpring(show && openProgress->Animated.get === 1. ? 1. : 0., fastSpring),
          ),
          "transform": JsValue.toUnknown([
            {"translateY": withClampedSpring(show ? 0. : -30., fastSpring)},
          ]),
        },
      )
    })
    let animatedFooterStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
      let show = showControls && dismissSwipeTranslateY->Animated.get === 0.
      Style.Object(
        dict{
          "flexGrow": JsValue.toUnknown(1),
          "pointerEvents": JsValue.toUnknown(show ? "box-none" : "none"),
          "opacity": JsValue.toUnknown(
            withClampedSpring(show && openProgress->Animated.get === 1. ? 1. : 0., fastSpring),
          ),
          "transform": JsValue.toUnknown([
            {"translateY": withClampedSpring(show ? 0. : 30., fastSpring)},
          ]),
        },
      )
    })
    let activeThumbRef = switch images->Bindings.JsArray.getOptional(imageIndex) {
    | Some(image) => image.thumbRef
    | None => Nullable.undefined
    }
    // Update the actual shared map in place: the selected thumbnail may differ
    // from the one the lightbox was opened from.
    let setActiveThumbRect = React.useCallback2(@directive("'worklet'") rect => {
      thumbRects->Animated.modify(
        @directive("'worklet'") rects => {
          rects->Bindings.JsObject.setNumeric(imageIndex, rect)
          rects
        },
      )
    }, (imageIndex, thumbRects))
    let handleRequestClose = React.useCallback4(() => {
      if isAnimated && JsValue.isTruthy(activeThumbRef) {
        setActiveThumbRect(MeasureThumb.measureThumb(activeThumbRef))
      }
      onRequestClose()
    }, (isAnimated, activeThumbRef, setActiveThumbRect, onRequestClose))
    let onDismissSwipe = React.useCallback5(@directive("'worklet'") () => {
      if isAnimated {
        switch activeThumbRef->Nullable.toOption {
        | Some(ref) => setActiveThumbRect(measure(ref))
        | None => ()
        }
        // Start closing immediately on UI thread rather than waiting on JS.
        openProgress->Animated.set(withClampedSpring(0., slowSpring))
      } else {
        openProgress->Animated.set(0.)
      }
      Animated.scheduleOnRN(onRequestClose)
    }, (isAnimated, activeThumbRef, setActiveThumbRect, openProgress, onRequestClose))
    let onTap = React.useCallback0(() => setShowControls(BoolUpdate.Modify(show => !show)))
    let onZoom = React.useCallback0(nextIsScaled => {
      setIsScaled(nextIsScaled)
      if nextIsScaled {
        setShowControls(BoolUpdate.Set(false))
      }
    })
    // Set Android system UI style for the lightbox and restore on unmount.
    let t = RescriptUi.useTheme()
    React.useEffect1(() => {
      setSystemUITheme(#lightbox, t)
      Some(() => setSystemUITheme(#theme, t))
    }, [t])

    <Animated.StyledView style={Style.Array([styles.container, containerStyle])}>
      <SystemUi.StatusBar
        animated=true style=#light hidden={(isScaled && !RescriptUi.isLiquidGlass) || !showControls}
      />
      <SystemUi.NavigationBar style=#light hidden=false />
      <Animated.StyledView
        style={Style.Array([styles.backdrop, backdropStyle])} renderToHardwareTextureAndroid=true
      />
      <Bindings.NativePager
        scrollEnabled={!isScaled}
        initialPage=initialImageIndex
        onPageSelected={e => {
          let next = e.nativeEvent.position
          if next !== imageIndex {
            onIndexChange->Option.forEach(f => f(next))
          }
          setImageIndex(
            IntUpdate.Modify(
              prev => {
                switch metricsContext {
                | Some(context) if prev !== next =>
                  ax->PostUi.metric(
                    "post:photoEmbed:lightboxSwipe",
                    dict{
                      "layout": JsValue.toUnknown(context.layout),
                      "fromImage": JsValue.toUnknown(Int.toFloat(prev) + 1.),
                      "toImage": JsValue.toUnknown(Int.toFloat(next) + 1.),
                      "totalImages": JsValue.toUnknown(images->Array.length),
                      "postUri": JsValue.toUnknown(context.postUri),
                      "postAuthorDid": JsValue.toUnknown(context.postAuthorDid),
                      "feedDescriptor": JsValue.toUnknown(context.feedDescriptor),
                    },
                  )
                | _ => ()
                }
                next
              },
            ),
          )
          setIsScaled(false)
        }}
        onPageScrollStateChanged={e =>
          setIsDragging(e["nativeEvent"]["pageScrollState"] !== "idle")}
        overdrag=true
        style=styles.pager
      >
        {images
        ->Bindings.JsArray.mapWithIndex((imageSrc, i) =>
          <Bindings.NativeView key={Int.toString(i) ++ "-" ++ imageSrc.uri}>
            <LightboxImage
              onTap
              onZoom
              imageSrc
              onRequestClose=handleRequestClose
              isScrollViewBeingDragged=isDragging
              showControls={showControls && !isDismissSwiping}
              safeAreaRef
              isScaled
              isDismissing
              isActive={i === imageIndex}
              dismissSwipeTranslateX
              dismissSwipeTranslateY
              onDismissSwipe
              openProgress
              thumbRects
              imageIndex=i
            />
          </Bindings.NativeView>
        )
        ->React.array}
      </Bindings.NativePager>
      <Bindings.NativeView.Styled style=styles.controls pointerEvents=#"box-none">
        <Animated.StyledView
          style=animatedHeaderStyle pointerEvents=#"box-none" renderToHardwareTextureAndroid=true
        >
          <LightboxHeader
            onRequestClose=handleRequestClose
            onPressShare={() => onPressShare((images->Array.getUnsafe(imageIndex)).uri)}
            onPressSave={() => onPressSave((images->Array.getUnsafe(imageIndex)).uri)}
            imageCount={Int.toFloat(images->Array.length)}
            activeIndex={Int.toFloat(imageIndex)}
          />
        </Animated.StyledView>
        <Animated.StyledView
          style=animatedFooterStyle
          pointerEvents=#"box-none"
          renderToHardwareTextureAndroid={!isAltExpanded}
        >
          <LightboxFooter
            altText={(images->Array.getUnsafe(imageIndex)).alt}
            isAltExpanded
            onToggleAltExpanded={() => setIsAltExpanded(BoolUpdate.Modify(e => !e))}
          />
        </Animated.StyledView>
      </Bindings.NativeView.Styled>
    </Animated.StyledView>
  })

  let make = \"ImageView"
}

let \"ImageViewRoot" = React.component(@directive("'use no memo'") (
  {lightbox: nextLightbox, onRequestClose, onPressSave, onPressShare}: props,
) => {
  let safeAreaRef = Animated.useViewAnimatedRef()
  let (activeLightbox, setActiveLightbox) = Bindings.ReactState.useNullRecordState(nextLightbox)
  // Keep the index outside the orientation-keyed child so rotation preserves it.
  let (imageIndex, setImageIndex) = IntUpdate.useState(
    switch nextLightbox {
    | Null.Value(lightbox) => lightbox.index
    | Null => 0
    },
  )
  let (orientation, setOrientation) = Bindings.ReactState.useVariantState(#portrait)
  let openProgress = Animated.useSharedValue(0.)
  let thumbRects: thumbRects = Animated.useSharedValue(dict{})
  switch (activeLightbox, nextLightbox) {
  | (Null, Null.Value(lightbox)) =>
    setActiveLightbox(nextLightbox)
    setImageIndex(IntUpdate.Set(lightbox.index))
  | _ => ()
  }

  React.useEffect3(() => {
    switch nextLightbox {
    | Null => None
    | Null.Value(lightbox) =>
      let initial = dict{}
      lightbox.images->Bindings.JsArray.forEachWithIndex(
        (img, i) => {
          let rect = img.thumbRect
          initial->Bindings.JsObject.setNumeric(i, typeof(rect) === #undefined ? Null.null : rect)
        },
      )
      thumbRects->Animated.set(initial)
      let isAnimated = canAnimate(lightbox)
      Animated.scheduleOnUI3(animateOpenProgress, openProgress, 1., isAnimated)
      Some(() => Animated.scheduleOnUI3(animateOpenProgress, openProgress, 0., isAnimated))
    }
  }, (nextLightbox, openProgress, thumbRects))

  let onFullyClosed = React.useCallback1(() => {
    setActiveLightbox(Null.null)
    Animated.scheduleOnUI(@directive("'worklet'") () => thumbRects->Animated.set(dict{}))
    Bindings.NativeApi.requestIdleCallback(
      () => Bindings.ExpoImage.clearMemoryCache()->ignore,
    )->ignore
  }, [thumbRects])

  Animated.useReactionWithPrevious(
    @directive("'worklet'") () => openProgress->Animated.get === 0.,
    @directive("'worklet'") (isGone, wasGone) => {
      if isGone && !JsValue.isTruthy(wasGone) {
        Animated.scheduleOnRN(onFullyClosed)
      }
    },
  )
  // Hide the corresponding thumbnail while the displayed image lifts away.
  let thumbRefs = switch activeLightbox {
  | Null.Value(lightbox) => lightbox.images->Bindings.JsArray.map(img => img.thumbRef)
  | Null => []
  }
  let hiddenThumbIndex = Animated.useSharedValue(-1)
  Animated.useReactionWithPrevious(
    @directive("'worklet'") () => openProgress->Animated.get > 0. ? imageIndex : -1,
    @directive("'worklet'") (nextIndex, _) => {
      let prevIndex = hiddenThumbIndex->Animated.get
      if nextIndex !== prevIndex {
        setThumbHidden(thumbRefs->Array.getUnsafe(prevIndex), false)
        setThumbHidden(thumbRefs->Array.getUnsafe(nextIndex), true)
        hiddenThumbIndex->Animated.set(nextIndex)
      }
    },
  )
  // Delay rotation unlock until after the open animation. Restore the iPhone's
  // portrait-only layout when leaving the viewer.
  Animated.useReactionWithPrevious(
    @directive("'worklet'") () => openProgress->Animated.get === 1.,
    @directive("'worklet'") (isOpen, wasOpen) => {
      if isPortraitLocked {
        if isOpen && !JsValue.isTruthy(wasOpen) {
          Animated.scheduleOnRNReturning(unlockOrientation)
        } else if !isOpen && JsValue.isTruthy(wasOpen) {
          Animated.scheduleOnRNReturning1(lockOrientation, portraitUp)
        }
      }
    },
  )

  // Keep the outer host mounted to avoid first-frame flicker.
  <Bindings.NativeView.ModalAccessible
    style={Style.Array([
      styles.screen,
      JsValue.isTruthy(activeLightbox) ? Style.False : styles.screenHidden,
    ])}
    ariaModal=true
    accessibilityViewIsModal=true
    ariaHidden={!JsValue.isTruthy(activeLightbox)}
  >
    <Animated.RefLayoutView
      ref=safeAreaRef
      style={Style.Object(dict{"flex": JsValue.toUnknown(1)})}
      collapsable=false
      onLayout={e => {
        let layout = e.nativeEvent["layout"]
        setOrientation(layout.height > layout.width ? #portrait : #landscape)
      }}
    >
      {switch activeLightbox {
      | Null.Value(activeLightbox) =>
        <ImageView
          key={activeLightbox.id ++ "-" ++ (orientation :> string)}
          lightbox=activeLightbox
          imageIndex
          setImageIndex
          orientation
          onRequestClose
          onPressSave
          onPressShare
          safeAreaRef
          openProgress
          thumbRects
        />
      | Null => React.null
      }}
    </Animated.RefLayoutView>
  </Bindings.NativeView.ModalAccessible>
})

let make = \"ImageViewRoot"
