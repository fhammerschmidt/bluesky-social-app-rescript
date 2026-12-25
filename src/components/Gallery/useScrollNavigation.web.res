module Browser = Bindings.BrowserNavigation
@module("#/env") external isWebSafari: bool = "IS_WEB_SAFARI"
let scrollIdleMs = 150.

let useScrollNavigation = (
  {
    scrollRef,
    itemWidthsRef,
    currentIndexRef,
    itemCount,
    resetKey,
    onNavigate,
  }: GalleryNavigationTypes.scrollArgs,
) => {
  let stopRef = React.useRef(Null.null)
  React.useEffect6(() => {
    if itemCount <= 1. {
      None
    } else {
      switch GalleryNavigationTypes.node(scrollRef)->Nullable.toOption {
      | Some(el) if Bindings.JsValue.isTruthy(el) =>
        let isTouching = ref(false)
        let isUserScrolling = ref(false)
        let idleTimer = ref(None)
        let waitForIdle = () => {
          Bindings.Timer.clearOptionalTimeout(idleTimer.contents)
          idleTimer := Some(Bindings.Timer.setTimeout(() => {
              if !isTouching.contents {
                isUserScrolling := false
              }
            }, scrollIdleMs))
        }
        let onTouchStart = () => isTouching := true
        let onTouchEnd = () => {
          isTouching := false
          waitForIdle()
        }
        let onWheel = (e: Browser.wheelEvent) => {
          if !isWebSafari && !(!e.shiftKey && Math.abs(e.deltaX) <= Math.abs(e.deltaY)) {
            isUserScrolling := true
            waitForIdle()
          }
        }
        let onScroll = () => {
          if isTouching.contents {
            isUserScrolling := true
          }
          if isUserScrolling.contents {
            waitForIdle()
            let index = GalleryOffsets.getIndexForOffset(
              itemWidthsRef.current,
              Browser.scrollLeft(el),
              itemCount,
            )
            if index !== currentIndexRef.current {
              onNavigate(index)
            }
          }
        }
        let stopUserScrolling = () => {
          Bindings.Timer.clearOptionalTimeout(idleTimer.contents)
          isTouching := false
          isUserScrolling := false
        }
        stopRef.current = Null.make(stopUserScrolling)
        let onKeyDown = (e: Browser.keyboardEvent) => {
          if !(["Shift", "Control", "Alt", "Meta"]->Array.includes(e.key)) {
            stopUserScrolling()
          }
        }
        el->Browser.addKeydown(onKeyDown)
        el->Browser.addSimpleListener(#mousedown, stopUserScrolling)
        el->Browser.addPassiveSimpleListener(#touchstart, onTouchStart, {passive: true})
        el->Browser.addSimpleListener(#touchend, onTouchEnd)
        el->Browser.addSimpleListener(#touchcancel, onTouchEnd)
        el->Browser.addWheelListener(onWheel, {passive: true})
        el->Browser.addPassiveSimpleListener(#scroll, onScroll, {passive: true})
        Some(
          () => {
            stopUserScrolling()
            stopRef.current = Null.null
            el->Browser.removeKeydown(onKeyDown)
            el->Browser.removeSimpleListener(#mousedown, stopUserScrolling)
            el->Browser.removeSimpleListener(#touchstart, onTouchStart)
            el->Browser.removeSimpleListener(#touchend, onTouchEnd)
            el->Browser.removeSimpleListener(#touchcancel, onTouchEnd)
            el->Browser.removeWheelListener(onWheel)
            el->Browser.removeSimpleListener(#scroll, onScroll)
          },
        )
      | _ => None
      }
    }
  }, (scrollRef, itemWidthsRef, currentIndexRef, itemCount, resetKey, onNavigate))
  // The original production React Compiler memoizes this cancel handle.
  React.useCallback0(() => stopRef.current->Null.toOption->Option.forEach(stop => stop()))
}
