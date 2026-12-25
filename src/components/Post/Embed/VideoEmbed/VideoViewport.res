let nearScreenContext = React.createContext(false)
Bindings.ReactState.setContextDisplayName(nearScreenContext, "VideoNearScreenContext")

module NearScreenProvider = {
  let make = React.Context.provider(nearScreenContext)
}

type props = {
  children: React.element,
  sendPosition: float => unit,
  isAnyViewActive: bool,
}

// Track the visible centre of each near-screen embed. Observation stops during
// fullscreen because responsive reflow could otherwise unmount its player.
let \"ViewportObserver" = React.component(({children, sendPosition, isAnyViewActive}: props) => {
  let elementRef = React.useRef(Null.null)
  let (nearScreen, setNearScreen) = Bindings.ReactState.useBoolState(false)
  let (isFullscreen, _) = UseFullscreen.useFullscreen(None)
  React.useEffect2(() => {
    switch elementRef.current {
    | Null.Value(element) if !isFullscreen =>
      let observer = Bindings.IntersectionObserver.makeViewport(
        entries => {
          switch entries->Array.get(0) {
          | Some(entry) =>
            setNearScreen(entry.isIntersecting)
            sendPosition(entry.boundingClientRect.y + entry.boundingClientRect.height / 2.0)
          | None => ()
          }
        },
        {rootMargin: "50% 0px"},
      )
      Bindings.IntersectionObserver.observe(observer, element)
      Some(() => Bindings.IntersectionObserver.disconnect(observer))
    | _ => None
    }
  }, (sendPosition, isFullscreen))

  // Scroll events on inner containers are captured, one measurement per frame.
  React.useEffect3(() => {
    switch elementRef.current {
    | Null.Value(element) if nearScreen && !isFullscreen =>
      let frame = ref(0.0)
      let measure = () => {
        frame := 0.0
        let rect = Bindings.NativeView.boundingClientRect(element)
        sendPosition(rect.y + rect.height / 2.0)
      }
      let schedule = () => {
        if !Bindings.JsValue.isTruthy(frame.contents) {
          frame := Bindings.NativeView.requestAnimationFrame(measure)
        }
      }
      Bindings.BrowserNavigation.addDocumentScroll(schedule, {capture: true, passive: true})
      Bindings.BrowserNavigation.addWindowResize(schedule, {passive: true})
      Some(
        () => {
          Bindings.BrowserNavigation.removeDocumentScroll(schedule, {capture: true})
          Bindings.BrowserNavigation.removeWindowResize(schedule)
          if Bindings.JsValue.isTruthy(frame.contents) {
            Bindings.NativeView.cancelAnimationFrame(frame.contents)
          }
        },
      )
    | _ => None
    }
  }, (nearScreen, isFullscreen, sendPosition))

  // Report the initial centre before any scroll event when no view is active.
  React.useEffect2(() => {
    switch elementRef.current {
    | Null.Value(element) if !isAnyViewActive =>
      let rect = Bindings.NativeView.boundingClientRect(element)
      sendPosition(rect.y + rect.height / 2.0)
    | _ => ()
    }
    None
  }, (isAnyViewActive, sendPosition))

  <Bindings.NativeView.RefView
    ref=elementRef style={Bindings.NativeStyle.Array([RescriptUi.flex1, RescriptUi.flexRow])}
  >
    <NearScreenProvider value=nearScreen>{children}</NearScreenProvider>
  </Bindings.NativeView.RefView>
})

type nearScreenProps = {children: React.element}

let \"OnlyNearScreen" = React.component(({children}: nearScreenProps) =>
  React.useContext(nearScreenContext) ? children : React.null
)

module Observer = {
  let make = \"ViewportObserver"
}

module NearScreen = {
  let make = \"OnlyNearScreen"
}
