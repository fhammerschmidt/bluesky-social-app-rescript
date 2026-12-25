type props = {
  isFromSelf: bool,
  onReply: unit => unit,
  enabled?: bool,
  children: GestureHandler.panGesture => React.element,
}

let \"SwipeToReply": React.component<props>
