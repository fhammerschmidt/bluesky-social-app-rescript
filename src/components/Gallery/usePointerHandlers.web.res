module Browser = Bindings.BrowserNavigation
module JsValue = Bindings.JsValue
@module("#/env") external isWebSafari: bool = "IS_WEB_SAFARI"

let dragThreshold = 3.
let flickDecay = 0.85
let flickMinVelocity = 0.1
let advanceThreshold = 0.15
let frameMs = 1000. / 60.
let settleDuration = 700.
let overscrollResistance = 0.4
let bounceDuration = 700.

let whichByDistance = (itemWidths, currentIndex, distance, direction, itemCount) => {
  let remaining = ref(distance)
  let i = ref(currentIndex)
  while remaining.contents > 0. && i.contents >= 0. && i.contents < itemCount {
    let w =
      Bindings.JsMap.getOptional(itemWidths, i.contents)->Option.getOr(0.) +
        GalleryOffsets.\"ITEM_GAP"
    if remaining.contents > w {
      remaining := remaining.contents - w
      i := i.contents - direction
    } else if remaining.contents > w * advanceThreshold {
      i := i.contents - direction
      break
    } else {
      break
    }
  }
  Math.max(0., Math.min(i.contents, itemCount - 1.))
}

let translateX = (value: float) => `translateX(${JsValue.toString(-value)}px)`

let usePointerHandlers = (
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
      switch GalleryNavigationTypes.node(scrollRef)->Nullable.toOption {
      | Some(el) if JsValue.isTruthy(el) =>
        let isDragging = ref(false)
        let isMouseDown = ref(false)
        let startX = ref(0.)
        let dragScrollLeft = ref(0.)
        let delta = ref(0.)
        let prevDelta = ref(0.)
        let velo = ref(0.)
        let t = ref(0.)
        let stopTween = ref(Null.null)
        let localIndex = ref(currentIndexRef.current)
        let overscrollX = ref(0.)
        el->Browser.style->Browser.setCursor("grab")

        let clearOverscroll = () => {
          overscrollX := 0.
          el->Browser.style->Browser.setTransform("")
        }
        let cancelTween = () =>
          switch stopTween.contents {
          | Null.Value(stop) =>
            stop()
            stopTween := Null.null
          | _ => ()
          }
        let cancel = () => {
          cancelTween()
          isMouseDown := false
          isDragging := false
          clearOverscroll()
          el->Browser.style->Browser.setCursor("grab")
          el->Browser.style->Browser.setUserSelect("")
        }
        cancelRef.current = Null.make(cancel)

        // Allow mousedown focus/selection, but suppress native image/link drags.
        let onDragStart = (e: Browser.mouseEvent) =>
          switch e.target->Nullable.toOption {
          | Some(target) =>
            switch Browser.closestValue(target) {
            | Some(closest)
              if JsValue.isTruthy(Browser.applyClosest(closest, target, ["img, a"])) =>
              e->Browser.preventMouseDefault
            | _ => ()
            }
          | _ => ()
          }
        let onMouseDown = (e: Browser.mouseEvent) => {
          if (
            e.button === 0. &&
            !e.defaultPrevented &&
            !DomUtils.isEditableTarget(JsValue.toUnknown(e.target))
          ) {
            cancelTween()
            clearOverscroll()
            isMouseDown := true
            isDragging := false
            localIndex := currentIndexRef.current
            startX := e.pageX
            dragScrollLeft := Browser.scrollLeft(el)
            delta := 0.
            prevDelta := 0.
            velo := 0.
            t := e.timeStamp
          }
        }
        let onMouseMove = (e: Browser.mouseEvent) => {
          if isMouseDown.contents {
            let x = e.pageX - startX.contents
            if isDragging.contents || !(Math.abs(x) < dragThreshold) {
              if !isDragging.contents {
                isDragging := true
                el->Browser.style->Browser.setCursor("grabbing")
                el->Browser.style->Browser.setUserSelect("none")
                if Browser.contains(el, Browser.activeElement) {
                  switch Browser.activeElement->Nullable.toOption {
                  | Some(node) =>
                    switch Browser.blurValue(node) {
                    | Some(blur) => Browser.applyBlur(blur, node, [])
                    | _ => ()
                    }
                  | _ => ()
                  }
                }
                // Do not retain a text selection from dragging across content.
                switch Browser.selectionValue(Browser.globalWindow) {
                | Some(getSelection) =>
                  switch Browser.applySelection(
                    getSelection,
                    Browser.globalWindow,
                    [],
                  )->Nullable.toOption {
                  | Some(selection) => selection->Browser.removeAllRanges
                  | _ => ()
                  }
                | _ => ()
                }
              }
              e->Browser.preventMouseDefault
              let elapsedValue = e.timeStamp - t.contents
              let elapsed = JsValue.isTruthy(elapsedValue) ? elapsedValue : 1.
              prevDelta := delta.contents
              delta := x
              velo := (delta.contents - prevDelta.contents) / (elapsed * frameMs)
              t := e.timeStamp
              let desiredScroll = dragScrollLeft.contents - delta.contents
              let maxScroll = Browser.scrollWidth(el) - Browser.clientWidth(el)

              if desiredScroll < 0. {
                scrollTo({offset: 0.})
                overscrollX := desiredScroll * overscrollResistance
                el->Browser.style->Browser.setTransform(translateX(overscrollX.contents))
              } else if desiredScroll > maxScroll {
                scrollTo({offset: maxScroll})
                overscrollX := (desiredScroll - maxScroll) * overscrollResistance
                el->Browser.style->Browser.setTransform(translateX(overscrollX.contents))
              } else {
                scrollTo({offset: desiredScroll})
                if overscrollX.contents !== 0. {
                  clearOverscroll()
                }
              }

              if overscrollX.contents === 0. {
                localIndex := GalleryOffsets.getIndexForOffset(
                  itemWidthsRef.current,
                  desiredScroll,
                  itemCount,
                )
              }
            }
          }
        }
        let onMouseUp = () => {
          if isMouseDown.contents {
            let wasDragging = isDragging.contents
            isMouseDown := false
            isDragging := false
            el->Browser.style->Browser.setCursor("grab")
            el->Browser.style->Browser.setUserSelect("")
            if wasDragging {
              let suppressClick = (e: Browser.mouseEvent) => {
                e->Browser.preventMouseDefault
                e->Browser.stopMousePropagation
              }
              el->Browser.addClickListener(suppressClick, {once: true, capture: true})
              // Do not swallow a later real click if release happened elsewhere.
              Bindings.Timer.setTimeout(
                () => el->Browser.removeClickListener(suppressClick, {capture: true}),
                0.,
              )->ignore

              if overscrollX.contents !== 0. {
                let targetIndex = overscrollX.contents > 0. ? itemCount - 1. : 0.
                let fromOverscroll = overscrollX.contents
                stopTween := Null.make(
                  Tween.tween(fromOverscroll, 0., bounceDuration)(
                    v => el->Browser.style->Browser.setTransform(translateX(v)),
                    Some(
                      () => {
                        stopTween := Null.null
                        clearOverscroll()
                        onSettle(targetIndex)
                      },
                    ),
                  ),
                )
              } else {
                let v = ref(Math.abs(velo.contents))
                let restingDistance = ref(0.)
                while v.contents > flickMinVelocity {
                  v := v.contents * flickDecay
                  restingDistance := restingDistance.contents + v.contents
                }
                let direction = delta.contents < 0. ? -1. : 1.
                let totalDistance = Math.abs(delta.contents) + restingDistance.contents
                let targetIndex = whichByDistance(
                  itemWidthsRef.current,
                  localIndex.contents,
                  totalDistance,
                  direction,
                  itemCount,
                )
                let from = Browser.scrollLeft(el)
                let to = Math.max(
                  0.,
                  Math.min(
                    GalleryOffsets.getOffsetForIndex(itemWidthsRef.current, targetIndex),
                    Browser.scrollWidth(el) - Browser.clientWidth(el),
                  ),
                )
                if from === to {
                  onSettle(targetIndex)
                } else {
                  stopTween := Null.make(
                    Tween.tween(from, to, settleDuration)(
                      v => scrollTo({offset: v}),
                      Some(
                        () => {
                          stopTween := Null.null
                          onSettle(targetIndex)
                        },
                      ),
                    ),
                  )
                }
              }
            }
          }
        }

        // Safari lacks the horizontal overscroll containment used by other
        // browsers. A non-passive horizontal wheel listener prevents history navigation.
        let onWheel = (e: Browser.wheelEvent) => {
          if isWebSafari && !(Math.abs(e.deltaX) <= Math.abs(e.deltaY)) {
            e->Browser.preventWheelDefault
            cancelTween()
            if overscrollX.contents !== 0. {
              clearOverscroll()
            }
            let maxScroll = Browser.scrollWidth(el) - Browser.clientWidth(el)
            let next = Math.max(0., Math.min(Browser.scrollLeft(el) + e.deltaX, maxScroll))
            scrollTo({offset: next})
            let index = GalleryOffsets.getIndexForOffset(itemWidthsRef.current, next, itemCount)
            if index !== currentIndexRef.current {
              localIndex := index
              onSettle(index)
            }
          }
        }
        el->Browser.addMouseListener(#mousedown, onMouseDown)
        el->Browser.addMouseListener(#dragstart, onDragStart)
        el->Browser.addWheelListener(onWheel, {passive: false})
        Browser.addWindowMouseMove(onMouseMove)
        Browser.addWindowMouseUp(onMouseUp)
        Some(
          () => {
            el->Browser.removeMouseListener(#mousedown, onMouseDown)
            el->Browser.removeMouseListener(#dragstart, onDragStart)
            el->Browser.removeWheelListener(onWheel)
            Browser.removeWindowMouseMove(onMouseMove)
            Browser.removeWindowMouseUp(onMouseUp)
            cancel()
            cancelRef.current = Null.null
            el->Browser.style->Browser.setCursor("")
          },
        )
      | _ => None
      }
    }
  }, (scrollRef, itemWidthsRef, currentIndexRef, scrollTo, onSettle, itemCount, resetKey))
  // Retain the original production React Compiler's stable cancellation handle.
  React.useCallback0(() => cancelRef.current->Null.toOption->Option.forEach(cancel => cancel()))
}
