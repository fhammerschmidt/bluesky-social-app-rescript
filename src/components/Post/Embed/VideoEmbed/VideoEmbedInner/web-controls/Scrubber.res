module Pointer = Bindings.BrowserPointer
module Browser = Bindings.BrowserNavigation
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
@module("#/env") external isFirefox: bool = "IS_WEB_FIREFOX"
@module("#/env") external isTouchDevice: bool = "IS_WEB_TOUCH_DEVICE"

type props = {
  duration: float,
  currentTime: float,
  onSeek: float => unit,
  onSeekEnd: unit => unit,
  onSeekStart: unit => unit,
  seekLeft: unit => unit,
  seekRight: unit => unit,
  togglePlayPause: unit => unit,
  drawFocus: unit => unit,
}

let \"Scrubber" = React.component((
  {
    duration,
    currentTime,
    onSeek,
    onSeekEnd,
    onSeekStart,
    seekLeft,
    seekRight,
    togglePlayPause,
    drawFocus,
  }: props,
) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let (scrubberActive, setScrubberActive) = Bindings.ReactState.useBoolState(false)
  let {
    state: hovered,
    onIn: onStartHover,
    onOut: onEndHover,
  } = UseInteractionState.useInteractionState()
  let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
  let (seekPosition, setSeekPosition) = Bindings.ReactState.useFloatState(0.)
  let isSeekingRef = React.useRef(false)
  let barRef = React.useRef(Nullable.null)
  let circleRef = React.useRef(Nullable.null)

  let seek = React.useCallback2(event => {
    switch barRef.current->Nullable.toOption {
    | None => ()
    | Some(bar) =>
      let {left, width} = Pointer.horizontalRect(bar)
      let percent = Numbers.clamp((Pointer.clientX(event) - left) / width, 0., 1.) * duration
      onSeek(percent)
      setSeekPosition(percent)
    }
  }, (duration, onSeek))
  let onPointerDown = React.useCallback2(event => {
    switch Pointer.target(event) {
    | Element(target) =>
      ReactEvent.Pointer.preventDefault(event)
      target->Pointer.setPointerCapture(Pointer.pointerId(event))
      isSeekingRef.current = true
      seek(event)
      setScrubberActive(true)
      onSeekStart()
    | _ => ()
    }
  }, (seek, onSeekStart))
  let onPointerMove = React.useCallback1(event => {
    if isSeekingRef.current {
      ReactEvent.Pointer.preventDefault(event)
      seek(event)
    }
  }, [seek])
  let onPointerUp = React.useCallback1(event => {
    let target = Pointer.target(event)
    if isSeekingRef.current {
      switch target {
      | Element(target) =>
        ReactEvent.Pointer.preventDefault(event)
        target->Pointer.releasePointerCapture(Pointer.pointerId(event))
        isSeekingRef.current = false
        onSeekEnd()
        setScrubberActive(false)
      | _ => ()
      }
    }
  }, [onSeekEnd])
  React.useEffect2(() => {
    // Firefox can click the underlying element when a captured pointer is
    // released outside it. Prevent clicks globally only while seeking.
    if isFirefox && scrubberActive {
      Browser.body->Browser.classList->Browser.addClass("force-no-clicks")
      Some(() => Browser.body->Browser.classList->Browser.removeClass("force-no-clicks"))
    } else {
      None
    }
  }, (scrubberActive, onSeekEnd))
  React.useEffect5(() =>
    switch circleRef.current->Nullable.toOption {
    | Some(circle) if focused =>
      let abortController = Bindings.Abort.make()
      circle->Browser.addAbortKeydown(
        event => {
          switch event.key {
          | " " =>
            Browser.preventKeyDefault(event)
            drawFocus()
            togglePlayPause()
          | "ArrowLeft" =>
            Browser.preventKeyDefault(event)
            drawFocus()
            seekLeft()
          | "ArrowRight" =>
            Browser.preventKeyDefault(event)
            drawFocus()
            seekRight()
          | _ => ()
          }
        },
        {signal: Bindings.Abort.signal(abortController)},
      )
      Some(() => Bindings.Abort.abort(abortController))
    | _ => None
    }
  , (focused, seekLeft, seekRight, togglePlayPause, drawFocus))
  let progress = scrubberActive ? seekPosition : currentTime
  let progressPercent = progress / duration * 100.
  if duration < 3. {
    React.null
  } else {
    <Bindings.NativeView.Interactive
      testID="scrubber"
      style={Style.Array([
        Style.Object(
          dict{
            "height": JsValue.toUnknown(isTouchDevice ? 32 : 18),
            "width": JsValue.toUnknown("100%"),
          },
        ),
        RescriptUi.flexShrink0,
        RescriptUi.pxXs,
      ])}
      onPointerEnter=onStartHover
      onPointerLeave=onEndHover
    >
      <div
        ref={ReactDOM.Ref.domRef(barRef)}
        style={ReactDOM.Style.unsafeAddStyle(
          {},
          {
            "flex": 1,
            "display": "flex",
            "alignItems": "center",
            "position": "relative",
            "cursor": scrubberActive ? "grabbing" : "grab",
            "padding": "4px 0",
          },
        )}
        onPointerDown
        onPointerMove
        onPointerUp
        onPointerCancel=onPointerUp
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedFull,
            RescriptUi.overflowHidden,
            Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(255, 255, 255, 0.4)")}),
            Style.Object(dict{"height": JsValue.toUnknown(hovered || scrubberActive ? 6 : 3)}),
            RescriptUi.web(Style.Object(dict{"transition": JsValue.toUnknown("height 0.1s ease")})),
          ])}
        >
          {duration > 0.
            ? <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.hFull,
                  Style.Object(
                    dict{"backgroundColor": JsValue.toUnknown(t.palette->RescriptUi.white)},
                  ),
                  Style.Object(
                    dict{"width": JsValue.toUnknown(`${JsValue.toString(progressPercent)}%`)},
                  ),
                ])}
              />
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
        <div
          ref={ReactDOM.Ref.domRef(circleRef)}
          ariaLabel={l(
            Lingui.msg({
              message: "Seek slider. Use the arrow keys to seek forwards and backwards, and space to play/pause",
            }),
          )}
          role="slider"
          ariaValuemax=duration
          ariaValuemin=0.
          ariaValuenow=currentTime
          ariaValuetext={l(
            Lingui.msgTag`${Lingui.Text(FormatTime.formatTime(currentTime))} of ${Lingui.Text(
              FormatTime.formatTime(duration),
            )}`,
          )}
          tabIndex=0
          onFocus={_ => onFocus()}
          onBlur={_ => onBlur()}
          style={ReactDOM.Style.unsafeAddStyle(
            {},
            {
              "position": "absolute",
              "height": 16,
              "width": 16,
              "left": `calc(${JsValue.toString(progressPercent)}% - 8px)`,
              "borderRadius": 8,
              "pointerEvents": "none",
            },
          )}
        >
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.wFull,
              RescriptUi.hFull,
              RescriptUi.roundedFull,
              Style.Object(dict{"backgroundColor": JsValue.toUnknown(t.palette->RescriptUi.white)}),
              Style.Object(
                dict{
                  "transform": JsValue.toUnknown([
                    {
                      "scale": hovered || scrubberActive || focused
                        ? (scrubberActive ? 1. : 0.6)
                        : 0.,
                    },
                  ]),
                },
              ),
            ])}
          />
        </div>
      </div>
    </Bindings.NativeView.Interactive>
  }
})

let make = \"Scrubber"
