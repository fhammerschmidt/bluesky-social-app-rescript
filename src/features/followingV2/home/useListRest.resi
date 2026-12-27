type handlers = Reanimated.contextualScrollHandlers<dict<unknown>>
type result = {scrollHandlers: handlers, onLayout: unit => unit, atRest: unit => promise<unit>}
let \"LIST_REST_QUIET_MS": float
let useListRest: (handlers, bool) => result
