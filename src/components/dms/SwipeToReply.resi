type props = {
  isFromSelf: bool,
  onReply: unit => unit,
  enabled?: bool,
  children: Bindings.GestureHandler.panGesture => React.element,
}

let \"SwipeToReply": React.component<props>
