let onMouseUp = event =>
  if ReactEvent.Mouse.button(event) === 1 {
    let target = BrowserNavigation.mouseTarget(event)
    if (
      Option.isNone(BrowserNavigation.closest(target, "a")) &&
      BrowserNavigation.tagName(target) !== "A"
    ) {
      BrowserNavigation.dispatchMouse(
        target,
        BrowserNavigation.makeClick({metaKey: true, bubbles: true}),
      )->ignore
    }
  }

let onMouseDown = event =>
  if ReactEvent.Mouse.button(event) === 1 {
    ReactEvent.Mouse.preventDefault(event)
  }

@react.component
let make = (~children=?) =>
  if AppEnv.isWeb {
    <div onMouseDown onMouseUp>{children->Option.getUnsafe}</div>
  } else {
    children->Option.getUnsafe
  }

let \"WebAuxClickWrapper" = make
