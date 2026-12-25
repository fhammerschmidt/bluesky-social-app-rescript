type t
type entry = {isIntersecting: bool}
type options = {threshold: float}
@val external constructor: unknown = "IntersectionObserver"
let available = () => typeof(constructor) != #undefined
@new external make: (array<entry> => unit, options) => t = "IntersectionObserver"
@send external observe: (t, NativeView.node) => unit = "observe"
@send external disconnect: t => unit = "disconnect"

type viewportEntry = {
  isIntersecting: bool,
  intersectionRatio: float,
  boundingClientRect: NativeDimensions.rect,
}

type viewportOptions = {rootMargin?: string, threshold?: float}

@new
external makeViewport: (array<viewportEntry> => unit, viewportOptions) => t = "IntersectionObserver"

@send external observeDom: (t, Dom.element) => unit = "observe"
