type result = {refs: ReactRef.callback<NativeView.scrollView>}
type options = {cursor?: string, outerRef?: ReactRef.t<NativeView.scrollView>}

let useDraggableScroll = ({?outerRef, ?cursor}: options) => {
  let cursor = cursor->Option.getOr("grab")
  let internalRef = React.useRef(Nullable.null)
  React.useEffect1(() => {
    if NativeApi.Platform.os !== "web" {
      None
    } else {
      let? Some(scroll) = internalRef.current->Nullable.toOption
      let? Some(slider) = NativeView.scrollableDomNode(scroll)->Nullable.toOption
      let isDragging = ref(false)
      let isMouseDown = ref(false)
      let startX = ref(0.)
      let scrollLeft = ref(0.)
      let mouseDown = (event: BrowserNavigation.mouseEvent) => {
        isMouseDown := true
        startX := event.pageX - BrowserGeometry.offsetLeft(slider)
        scrollLeft := BrowserGeometry.scrollLeft(slider)
        BrowserNavigation.setCursor(BrowserNavigation.style(slider), cursor)
      }
      let mouseUp = () => {
        if isDragging.contents {
          BrowserNavigation.addClickListener(
            slider,
            BrowserNavigation.stopMousePropagation,
            {once: true},
          )
        }
        isMouseDown := false
        isDragging := false
        BrowserNavigation.setCursor(BrowserNavigation.style(slider), "default")
      }
      let mouseMove = (event: BrowserNavigation.mouseEvent) => {
        if isMouseDown.contents {
          let x = event.pageX - BrowserGeometry.offsetLeft(slider)
          if Math.abs(x - startX.contents) >= 3. {
            isDragging := true
            BrowserNavigation.preventMouseDefault(event)
            BrowserGeometry.setScrollLeft(slider, scrollLeft.contents - (x - startX.contents))
            let active = BrowserNavigation.activeElement
            if BrowserNavigation.contains(slider, active) {
              switch active {
              | Nullable.Value(active) =>
                BrowserNavigation.blurValue(active)->Option.forEach(blur =>
                  BrowserNavigation.applyBlur(blur, active, [])
                )
              | _ => ()
              }
            }
          }
        }
      }
      BrowserNavigation.addMouseListener(slider, #mousedown, mouseDown)
      BrowserNavigation.addWindowMouseUp(mouseUp)
      BrowserNavigation.addWindowMouseMove(mouseMove)
      Some(
        () => {
          BrowserNavigation.removeMouseListener(slider, #mousedown, mouseDown)
          BrowserNavigation.removeWindowMouseUp(mouseUp)
          BrowserNavigation.removeWindowMouseMove(mouseMove)
        },
      )
    }
  }, [cursor])
  let refs = React.useMemo2(() =>
    node => {
      let refs = switch outerRef {
      | Some(outerRef) if JsValue.isTruthy(outerRef) => [ReactRef.Object(internalRef), outerRef]
      | _ => [ReactRef.Object(internalRef)]
      }
      ReactRefInterop.mergeRefs(refs)(node)
    }
  , (internalRef, outerRef))
  {refs: refs}
}
