// The actual scroll host is either the window or the contained list element.
type target = Window | Element(Dom.element)

let scrollWidth = target =>
  switch target {
  | Window => BrowserGeometry.documentElement(BrowserGeometry.document)->BrowserGeometry.scrollWidth
  | Element(node) => node->BrowserGeometry.scrollWidth
  }

let scrollHeight = target =>
  switch target {
  | Window =>
    BrowserGeometry.documentElement(BrowserGeometry.document)->BrowserGeometry.scrollHeight
  | Element(node) => node->BrowserGeometry.scrollHeight
  }

let clientWidth = target =>
  switch target {
  | Window => BrowserGeometry.innerWidth
  | Element(node) => node->BrowserGeometry.clientWidth
  }

let clientHeight = target =>
  switch target {
  | Window => BrowserGeometry.innerHeight
  | Element(node) => node->BrowserGeometry.clientHeight
  }

let scrollX = target =>
  switch target {
  | Window => BrowserGeometry.windowScrollX
  | Element(node) => node->BrowserGeometry.scrollLeft
  }

let scrollY = target =>
  switch target {
  | Window => BrowserGeometry.windowScrollY
  | Element(node) => node->BrowserGeometry.scrollTop
  }

let scrollTo = (target, options) =>
  switch target {
  | Window => BrowserGeometry.windowScrollTo(options)
  | Element(node) => node->BrowserGeometry.scrollTo(options)
  }

let addScrollListener = (target, handler) =>
  switch target {
  | Window => BrowserGeometry.addWindowScrollListener(handler)
  | Element(node) => node->BrowserGeometry.addScrollListener(handler)
  }

let removeScrollListener = (target, handler) =>
  switch target {
  | Window => BrowserGeometry.removeWindowScroll(handler)
  | Element(node) => node->BrowserGeometry.removeScrollListener(handler)
  }

/** Calls onMounted with the row once it's in the DOM, checking once a frame. */
let rec whenRowMounts = (getNode, onMounted, attempts) => {
  Timer.requestFrame(_ =>
    switch getNode() {
    | Some(node) => onMounted(node)
    | None if attempts > 1 => whenRowMounts(getNode, onMounted, attempts - 1)
    | _ => ()
    }
  )->ignore
}
