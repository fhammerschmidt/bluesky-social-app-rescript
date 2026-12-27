type handler = (Reanimated.scrollEvent, dict<unknown>) => unit

type handlers = {
  onBeginDrag: option<handler>,
  onEndDrag: option<handler>,
  onScroll: option<handler>,
  onMomentumEnd: option<handler>,
}

let useScrollHandlers: unit => handlers

type props = {
  children: React.element,
  onBeginDrag?: handler,
  onEndDrag?: handler,
  onScroll?: handler,
  onMomentumEnd?: handler,
}

let make: React.component<props>
let \"ScrollProvider": React.component<props>
