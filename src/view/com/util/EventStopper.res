type props = {
  style?: NativeStyle.t,
  children?: React.element,
  onKeyDown?: bool,
}

// Capture host events before they reach the surrounding interactive component.
let \"EventStopper" = React.component(({?style, ?children, ?onKeyDown}: props) => {
  let stop = event => NativeEvents.stopPropagation(event)
  React.jsx(
    NativeView.EventBoundary.make,
    {
      onStartShouldSetResponder: _ => true,
      onTouchEnd: stop,
      onClick: stop,
      onKeyDown: onKeyDown->Option.getOr(true) ? Some(stop) : None,
      style,
      children,
    },
  )
})

let make = \"EventStopper"
