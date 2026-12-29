// Once React mounts, render the replacement for the static HTML splash while the app starts.
module Style = NativeStyle
module Ui = RescriptUi

let size = 100.0
let ratio = 57.0 / 64.0

type props = {isReady: bool, children?: React.element}

@react.componentWithProps
let make = ({isReady, ?children}: props) => {
  let (isAnimationComplete, setIsAnimationComplete) = ReactState.useBoolState(false)
  let splashRef = React.useRef(Nullable.null)
  React.useEffect0(() => {
    // Double animation frame ensures the React version is painted before removal.
    Timer.requestFrame(_ => {
      Timer.requestFrame(
        _ => {
          BrowserGeometry.getElementById("splash")->Option.forEach(BrowserGeometry.remove)
        },
      )->ignore
    })->ignore
    None
  })
  React.useEffect1(() => {
    if !isReady {
      None
    } else {
      let reduceMotion = BrowserGeometry.matchMedia("(prefers-reduced-motion: reduce)").matches
      switch splashRef.current {
      | Nullable.Value(node) if !reduceMotion =>
        let animation = BrowserAnimation.animateRequired(
          node,
          [{opacity: 1.0, transform: "scale(1)"}, {opacity: 0.0, transform: "scale(1.5)"}],
          {duration: 300.0, easing: "cubic-bezier(0.25, 0.46, 0.45, 0.94)", fill: #forwards},
        )
        BrowserAnimation.setOnFinish(animation, () => setIsAnimationComplete(true))
        Some(() => BrowserAnimation.cancel(animation))
      | _ =>
        setIsAnimationComplete(true)
        None
      }
    }
  }, [isReady])
  <>
    {isReady ? children->Option.getOr(ReactElements.undefined) : ReactElements.falseNode}
    {if !isAnimationComplete {
      <div
        ref={ReactDOM.Ref.domRef(splashRef)}
        style={Ui.flattenToCSS([
          Ui.fixed,
          Ui.inset0,
          Ui.flex,
          Ui.alignCenter,
          Ui.justifyCenter,
          // Compensate for the -50px logo offset below.
          Style.Object(dict{"transformOrigin": JsValue.toUnknown("center calc(50% - 50px)")}),
        ])}
      >
        <NativeSvg.StyledRoot
          fill="none"
          viewBox="0 0 64 57"
          style={Style.Array([
            Ui.relative,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(size),
                "height": JsValue.toUnknown(size * ratio),
                "top": JsValue.toUnknown(-50.0),
              },
            ),
          ])}
        >
          <NativeSvg.StringPath
            fill="#006AFF"
            d="M13.873 3.805C21.21 9.332 29.103 20.537 32 26.55v15.882c0-.338-.13.044-.41.867-1.512 4.456-7.418 21.847-20.923 7.944-7.111-7.32-3.819-14.64 9.125-16.85-7.405 1.264-15.73-.825-18.014-9.015C1.12 23.022 0 8.51 0 6.55 0-3.268 8.579-.182 13.873 3.805ZM50.127 3.805C42.79 9.332 34.897 20.537 32 26.55v15.882c0-.338.13.044.41.867 1.512 4.456 7.418 21.847 20.923 7.944 7.111-7.32 3.819-14.64-9.125-16.85 7.405 1.264 15.73-.825 18.014-9.015C62.88 23.022 64 8.51 64 6.55c0-9.818-8.578-6.732-13.873-2.745Z"
          />
        </NativeSvg.StyledRoot>
      </div>
    } else {
      ReactElements.falseNode
    }}
  </>
}

let \"Splash" = make
