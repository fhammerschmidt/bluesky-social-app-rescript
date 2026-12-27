type handler = (Reanimated.scrollEvent, dict<unknown>) => unit

type handlers = {
  onBeginDrag: option<handler>,
  onEndDrag: option<handler>,
  onScroll: option<handler>,
  onMomentumEnd: option<handler>,
}

let context = React.createContext({
  onBeginDrag: None,
  onEndDrag: None,
  onScroll: None,
  onMomentumEnd: None,
})

ReactState.setContextDisplayName(context, "ScrollContext")

module Provider = {
  let make = React.Context.provider(context)
}

let useScrollHandlers = () => React.useContext(context)

type props = {
  children: React.element,
  onBeginDrag?: handler,
  onEndDrag?: handler,
  onScroll?: handler,
  onMomentumEnd?: handler,
}

// A child completely overrides the parent handlers, including absent handlers.
@react.componentWithProps
let make = ({children, ?onBeginDrag, ?onEndDrag, ?onScroll, ?onMomentumEnd}: props) => {
  let value = React.useMemo4(
    (): handlers => {onBeginDrag, onEndDrag, onScroll, onMomentumEnd},
    (onBeginDrag, onEndDrag, onScroll, onMomentumEnd),
  )
  <Provider value>{children}</Provider>
}

let \"ScrollProvider" = make
