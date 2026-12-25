module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module State = Bindings.ReactState
@module("#/env") external isSafari: bool = "IS_WEB_SAFARI"
@module("#/env") external isTouchDevice: bool = "IS_WEB_TOUCH_DEVICE"

type props = {
  muted: bool,
  changeMuted: State.BoolUpdate.update => unit,
  hovered: bool,
  onHover: unit => unit,
  onEndHover: unit => unit,
  drawFocus: unit => unit,
}

let sliderVolumeToVideoVolume = value => Math.pow(value / 100., ~exp=4.)
let videoVolumeToSliderVolume = value => Math.round(Math.pow(value, ~exp=1. / 4.) * 100.)

let \"VolumeControl" = React.component((
  {muted, changeMuted, hovered, onHover, onEndHover, drawFocus}: props,
) => {
  let l = Lingui.useLingui().translate
  let (volume, setVolume) = VideoVolumeContext.useVideoVolumeState()
  let onVolumeChange = React.useCallback3((event: ReactEvent.Form.t) => {
    drawFocus()
    let vol = sliderVolumeToVideoVolume(
      event->Bindings.BrowserInput.target->Bindings.BrowserInput.value->JsValue.toNumber,
    )
    setVolume(State.FloatUpdate.Set(vol))
    changeMuted(State.BoolUpdate.Set(vol === 0.))
  }, (setVolume, drawFocus, changeMuted))
  let sliderVolume = muted ? 0. : videoVolumeToSliderVolume(volume)
  let isZeroVolume = volume === 0.
  let onPressMute = React.useCallback4(() => {
    drawFocus()
    if isZeroVolume {
      setVolume(State.FloatUpdate.Set(1.))
      changeMuted(State.BoolUpdate.Set(false))
    } else {
      changeMuted(State.BoolUpdate.Modify(previous => !previous))
    }
  }, (drawFocus, setVolume, isZeroVolume, changeMuted))
  <Bindings.NativeView.Interactive
    onPointerEnter=onHover onPointerLeave=onEndHover style={Style.Array([RescriptUi.relative])}
  >
    {hovered && !isTouchDevice
      ? <Bindings.Reanimated.View
          entering={Bindings.Reanimated.fadeIn->Bindings.Reanimated.duration(100.)}
          exiting={Bindings.Reanimated.fadeOut->Bindings.Reanimated.duration(100.)}
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.wFull,
            Style.Object(
              dict{"height": JsValue.toUnknown(100), "bottom": JsValue.toUnknown("100%")},
            ),
          ])}
        >
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.mbXs,
              RescriptUi.px2xs,
              RescriptUi.pyXs,
              Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.6)")}),
              RescriptUi.roundedXs,
              RescriptUi.alignCenter,
            ])}
          >
            {Bindings.BrowserInput.range({
              type_: #range,
              min: 0.,
              max: 100.,
              value: sliderVolume,
              ariaLabel: l(Lingui.msg({message: "Volume"})),
              // Older Safari versions need the explicit pixel height.
              style: isSafari
                ? ReactDOM.Style.unsafeAddStyle({}, {"height": 92, "minHeight": "100%"})
                : {height: "100%"},
              onChange: onVolumeChange,
              orient: #vertical,
            })}
          </Bindings.NativeView>
        </Bindings.Reanimated.View>
      : Bindings.ReactElements.falseNode}
    <ControlButton
      active={muted || volume === 0.}
      activeLabel={l(Lingui.msg({message: "Unmute", context: "video"}))}
      inactiveLabel={l(Lingui.msg({message: "Mute", context: "video"}))}
      activeIcon=SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"
      inactiveIcon=SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded"
      onPress=onPressMute
    />
  </Bindings.NativeView.Interactive>
})

let make = \"VolumeControl"
