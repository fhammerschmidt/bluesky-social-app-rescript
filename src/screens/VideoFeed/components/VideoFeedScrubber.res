module Style = NativeStyle

// Rough minimum height of the write-reply button.
let \"VIDEO_PLAYER_BOTTOM_INSET" = 57.

module PlayerListener = {
  @react.component
  let make = (~player, ~setDuration, ~updateTime) => {
    ExpoVideo.useTimeUpdate(player, event => {
      let duration = ExpoVideo.duration(player)
      if duration !== 0. {
        setDuration(Math.round(duration))
      }
      Reanimated.scheduleOnUI2(updateTime, event.currentTime, duration)
    })
    React.null
  }
}

type props = {
  active: bool,
  player?: ExpoVideo.player,
  seekingAnimationSV: Reanimated.sharedValue<float>,
  scrollGesture: GestureHandler.nativeGesture,
  children?: React.element,
}

// The installed native gesture hook re-registers configuration when its
// object identity changes. Keep the original stable config across time updates.
let useScrubPanConfig = (
  scrollGesture,
  currentTimeSV,
  durationSV,
  isSeekingSV,
  seekProgressSV,
  seekingAnimationSV,
  screenWidth,
  seekBy,
) => {
  let withTiming = Reanimated.withTimingValue
  let clamp = Reanimated.clampValue
  ReactState.useMemo8((): GestureHandler.blockedHorizontalPanConfig => {
    block: scrollGesture,
    activeOffsetX: [-10., 10.],
    failOffsetY: [-10., 10.],
    onActivate: @directive("'worklet'") () => {
      seekProgressSV->Reanimated.set(currentTimeSV->Reanimated.get)
      isSeekingSV->Reanimated.set(true)
      seekingAnimationSV->Reanimated.set(withTiming(1., {duration: 500.}))
    },
    onUpdate: @directive("'worklet'") event => {
      let progress = event.x / screenWidth
      seekProgressSV->Reanimated.set(
        clamp(progress * durationSV->Reanimated.get, 0., durationSV->Reanimated.get),
      )
    },
    onDeactivate: @directive("'worklet'") event => {
      isSeekingSV->Reanimated.get->ignore
      let progress = event.x / screenWidth
      let newTime = clamp(progress * durationSV->Reanimated.get, 0., durationSV->Reanimated.get)
      // Optimistically set progress; seekBy exits the seeking state.
      seekProgressSV->Reanimated.set(newTime)
      Reanimated.scheduleOnRN1(seekBy, newTime - currentTimeSV->Reanimated.get)
    },
  }, (
    scrollGesture,
    currentTimeSV,
    durationSV,
    isSeekingSV,
    seekProgressSV,
    seekingAnimationSV,
    screenWidth,
    seekBy,
  ))
}

@react.componentWithProps
let make = ({active, ?player, seekingAnimationSV, scrollGesture, ?children}: props) => {
  let screenWidth = NativeSafeArea.useFrame().width
  let insets = NativeSafeArea.useInsets()
  let currentTimeSV = Reanimated.useSharedValue(0.)
  let durationSV = Reanimated.useSharedValue(0.)
  let (currentSeekTime, setCurrentSeekTime) = ReactState.useFloatState(0.)
  let (duration, setDuration) = ReactState.useFloatState(0.)
  let updateTime =
    @directive("'worklet'") (currentTime, duration) => {
      currentTimeSV->Reanimated.set(currentTime)
      if duration !== 0. {
        durationSV->Reanimated.set(duration)
      }
    }
  let isSeekingSV = Reanimated.useSharedValue(false)
  let seekProgressSV = Reanimated.useSharedValue(0.)

  Reanimated.useReactionWithPrevious(
    @directive("'worklet'") () => Math.round(seekProgressSV->Reanimated.get),
    @directive("'worklet'") (progress, previous) => {
      if Null.make(progress) !== previous {
        Reanimated.scheduleOnRN1(setCurrentSeekTime, progress)
      }
    },
  )

  let withTiming = Reanimated.withTimingValue
  let seekBy = React.useCallback3(time => {
    player->Option.forEach(player => ExpoVideo.seekBy(player, time))
    Timer.setTimeout(() => {
      Reanimated.scheduleOnUI(
        @directive("'worklet'") () => {
          isSeekingSV->Reanimated.set(false)
          seekingAnimationSV->Reanimated.set(withTiming(0., {duration: 500.}))
        },
      )
    }, 50.)->ignore
  }, (player, isSeekingSV, seekingAnimationSV))
  let scrubPanGesture = GestureHandler.useBlockedHorizontalPan(
    useScrubPanConfig(
      scrollGesture,
      currentTimeSV,
      durationSV,
      isSeekingSV,
      seekProgressSV,
      seekingAnimationSV,
      screenWidth,
      seekBy,
    ),
  )

  let timeStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "display": JsValue.toUnknown(seekingAnimationSV->Reanimated.get === 0. ? "none" : "flex"),
      "opacity": JsValue.toUnknown(seekingAnimationSV->Reanimated.get),
    },
  ))
  let interpolate = Reanimated.interpolateValue
  let barStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let currentTime = if isSeekingSV->Reanimated.get {
      seekProgressSV->Reanimated.get
    } else {
      currentTimeSV->Reanimated.get
    }
    let progress = currentTime === 0. ? 0. : currentTime / durationSV->Reanimated.get
    let isSeeking = seekingAnimationSV->Reanimated.get
    Style.Object(
      dict{
        "height": JsValue.toUnknown(isSeeking * 3. + 1.),
        "opacity": JsValue.toUnknown(interpolate(isSeeking, [0., 1.], [0.4, 0.6])),
        "width": JsValue.toUnknown(`${String.make(progress * 100.)}%`),
      },
    )
  })
  let trackStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "height": JsValue.toUnknown(seekingAnimationSV->Reanimated.get * 3. + 1.),
    },
  ))
  let childrenStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "opacity": JsValue.toUnknown(1. - seekingAnimationSV->Reanimated.get),
    },
  ))

  <>
    {switch player {
    | Some(player) if active => <PlayerListener player setDuration updateTime />
    | _ => React.null
    }}
    <Reanimated.View
      style={Style.Array([
        RescriptUi.absolute,
        Style.Object(
          dict{
            "left": JsValue.toUnknown(0.),
            "right": JsValue.toUnknown(0.),
            "bottom": JsValue.toUnknown(insets.bottom + 80.),
          },
        ),
        timeStyle,
      ])}
      pointerEvents=#none
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.textCenter, RescriptUi.fontSemiBold])}>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text5xl,
            Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])}),
          ])}
        >
          {React.string(FormatTime.formatTime(currentSeekTime))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text2xl,
            Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
          ])}
        >
          {React.string("  /  ")}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text5xl,
            Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
            Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])}),
          ])}
        >
          {React.string(FormatTime.formatTime(duration))}
        </RescriptUi.Text>
      </RescriptUi.Text>
    </Reanimated.View>
    <GestureHandler.Detector gesture=scrubPanGesture>
      <NativeView
        style={Style.Array([
          RescriptUi.relative,
          RescriptUi.wFull,
          RescriptUi.justifyEnd,
          Style.Object(
            dict{
              "paddingBottom": JsValue.toUnknown(insets.bottom),
              "minHeight": JsValue.toUnknown(
                insets.bottom + RescriptUi.spaceLg + \"VIDEO_PLAYER_BOTTOM_INSET",
              ),
            },
          ),
          RescriptUi.z10,
        ])}
      >
        <NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.relative])}>
          <Reanimated.View
            style={Style.Array([
              RescriptUi.wFull,
              Style.Object(
                dict{
                  "backgroundColor": JsValue.toUnknown("white"),
                  "opacity": JsValue.toUnknown(0.2),
                },
              ),
              trackStyle,
            ])}
          />
          <Reanimated.View
            style={Style.Array([
              RescriptUi.absolute,
              Style.Object(
                dict{
                  "top": JsValue.toUnknown(0.),
                  "left": JsValue.toUnknown(0.),
                  "backgroundColor": JsValue.toUnknown("white"),
                },
              ),
              barStyle,
            ])}
          />
        </NativeView>
        <Reanimated.View
          style={Style.Array([
            Style.Object(dict{"minHeight": JsValue.toUnknown(\"VIDEO_PLAYER_BOTTOM_INSET")}),
            childrenStyle,
          ])}
        >
          {children->Option.getOr(ReactElements.undefined)}
        </Reanimated.View>
      </NativeView>
    </GestureHandler.Detector>
  </>
}

let \"Scrubber" = make
