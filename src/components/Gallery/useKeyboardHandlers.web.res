module Browser = Bindings.BrowserNavigation
module JsValue = Bindings.JsValue

let settleDuration = 700.

let useKeyboardHandlers = (
  {
    scrollRef,
    itemWidthsRef,
    currentIndexRef,
    scrollTo,
    onSettle,
    itemCount,
    resetKey,
  }: GalleryNavigationTypes.navigationArgs,
) => {
  let cancelRef = React.useRef(Null.null)
  React.useEffect7(() => {
    if itemCount <= 1. {
      None
    } else {
      let stopTween = ref(Null.null)
      let pendingIndex = ref(Null.null)
      let cancel = () => {
        stopTween.contents->Null.toOption->Option.forEach(stop => stop())
        stopTween := Null.null
        pendingIndex := Null.null
      }
      cancelRef.current = Null.make(cancel)

      let onKeyDown = (e: Browser.keyboardEvent) => {
        if !(e.defaultPrevented || e.metaKey || e.ctrlKey || e.altKey || e.shiftKey) {
          switch GalleryNavigationTypes.node(scrollRef)->Nullable.toOption {
          | Some(el) if JsValue.isTruthy(el) && Browser.contains(el, Browser.activeElement) =>
            // Text fields and sliders own their own arrows.
            if (
              !(
                DomUtils.isEditableTarget(e.target) ||
                DomUtils.isEditableTarget(JsValue.toUnknown(Browser.activeElement))
              )
            ) {
              let current = switch pendingIndex.contents {
              | Null.Value(index) => index
              | _ => currentIndexRef.current
              }
              let targetIndex = switch e.key {
              | "ArrowRight" if current < itemCount - 1. => Some(current + 1.)
              | "ArrowLeft" if current > 0. => Some(current - 1.)
              | _ => None
              }
              switch targetIndex {
              | Some(index) =>
                e->Browser.preventKeyDefault
                switch stopTween.contents {
                | Null.Value(stop) =>
                  stop()
                  stopTween := Null.null
                | _ => ()
                }
                pendingIndex := Null.make(index)
                let from = Browser.scrollLeft(el)
                let to = Math.max(
                  0.,
                  Math.min(
                    GalleryOffsets.getOffsetForIndex(itemWidthsRef.current, index),
                    Browser.scrollWidth(el) - Browser.clientWidth(el),
                  ),
                )
                stopTween := Null.make(
                  Tween.tween(from, to, settleDuration)(
                    v => scrollTo({offset: v}),
                    Some(
                      () => {
                        stopTween := Null.null
                        pendingIndex := Null.null
                        onSettle(index)
                      },
                    ),
                  ),
                )
              | None => ()
              }
            }
          | _ => ()
          }
        }
      }
      Browser.addWindowKeydown(onKeyDown)
      Some(
        () => {
          Browser.removeWindowKeydown(onKeyDown)
          cancel()
          cancelRef.current = Null.null
        },
      )
    }
  }, (scrollRef, itemWidthsRef, currentIndexRef, scrollTo, onSettle, itemCount, resetKey))
  // The original production React Compiler memoizes this cancel handle.
  React.useCallback0(() => cancelRef.current->Null.toOption->Option.forEach(cancel => cancel()))
}
