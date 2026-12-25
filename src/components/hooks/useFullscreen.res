module Browser = Bindings.BrowserNavigation
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isFirefox: bool = "IS_WEB_FIREFOX"
@module("#/env") external isSafari: bool = "IS_WEB_SAFARI"

let fullscreenSubscribe = onChange => {
  Browser.addFullscreenChange(onChange)
  () => Browser.removeFullscreenChange(onChange)
}

let getFullscreenSnapshot = () => Bindings.JsValue.isTruthy(Browser.fullscreenElement)

let useFullscreen = (ref_: option<React.ref<Nullable.t<Browser.node>>>) => {
  if !isWeb {
    JsError.throwWithMessage("'useFullscreen' is a web-only hook")
  }
  let isFullscreen = React.useSyncExternalStore(
    ~subscribe=fullscreenSubscribe,
    ~getSnapshot=getFullscreenSnapshot,
  )
  let scrollYRef = React.useRef(Null.null)
  // Reacting to the store must not schedule another render.
  let prevIsFullscreenRef = React.useRef(isFullscreen)
  let toggleFullscreen = React.useCallback2(() => {
    if isFullscreen {
      Browser.exitFullscreen()->ignore
    } else {
      switch ref_ {
      | None => JsError.throwWithMessage("No ref provided")
      | Some(ref_) =>
        switch ref_.current->Nullable.toOption {
        | None => ()
        | Some(node) =>
          scrollYRef.current = Null.make(Browser.scrollY)
          Browser.requestFullscreen(node)->ignore
        }
      }
    }
  }, (isFullscreen, ref_))
  React.useEffect1(() => {
    let prevIsFullscreen = prevIsFullscreenRef.current
    if prevIsFullscreen !== isFullscreen {
      prevIsFullscreenRef.current = isFullscreen

      // Chromium does not always restore the scroll position after fullscreen.
      if prevIsFullscreen && !isFirefox && !isSafari {
        Bindings.Timer.setTimeout(() => {
          switch scrollYRef.current->Null.toOption {
          | None => ()
          | Some(y) =>
            Bindings.BrowserMedia.scrollTo(0., y)
            scrollYRef.current = Null.null
          }
        }, 100.)->ignore
      }
    }
    None
  }, [isFullscreen])
  (isFullscreen, toggleFullscreen)
}
