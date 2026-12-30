// Window's scroll overloads accept objects and coordinate pairs. An apply trap
// forwards the actual receiver and argument list without guessing the overload.
type scrollFunction
type scrollTrap = {apply: (scrollFunction, unknown, array<unknown>) => unknown}
@get external scrollMethod: BrowserNavigation.windowObject => scrollFunction = "scroll"
@get external scrollToMethod: BrowserNavigation.windowObject => scrollFunction = "scrollTo"
@set external setScrollMethod: (BrowserNavigation.windowObject, scrollFunction) => unit = "scroll"

@set
external setScrollToMethod: (BrowserNavigation.windowObject, scrollFunction) => unit = "scrollTo"

@new external observe: (scrollFunction, scrollTrap) => scrollFunction = "Proxy"

@val @scope("Reflect")
external apply: (scrollFunction, unknown, array<unknown>) => unknown = "apply"

let observeForcedScroll = notify => {
  let target = BrowserNavigation.globalWindow
  let trap = {
    apply: (fn, receiver, args) => {
      notify()
      apply(fn, receiver, args)
    },
  }
  target->setScrollMethod(observe(target->scrollMethod, trap))
  target->setScrollToMethod(observe(target->scrollToMethod, trap))
}
