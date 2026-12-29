// The DOM's optional Element.animate method has a host receiver. Read it
// once so unavailable methods and accessor-backed DOM implementations behave
// like the original optional method call.
type keyframe = {opacity?: float, transform?: string}
type options = {duration: float, easing: string, fill: [#forwards]}
type animate = (array<keyframe>, options) => unknown
@get external method: NativeView.node => Nullable.t<animate> = "animate"

@val @scope("Reflect")
external apply: (animate, NativeView.node, (array<keyframe>, options)) => unknown = "apply"

let animateHost = (host, keyframes, options) =>
  switch host {
  | Nullable.Value(host) =>
    switch method(host) {
    | Nullable.Value(animate) => apply(animate, host, (keyframes, options))->ignore
    | _ => ()
    }
  | _ => ()
  }

type animation
@send external animateRequired: (Dom.element, array<keyframe>, options) => animation = "animate"
@set external setOnFinish: (animation, unit => unit) => unit = "onfinish"
@send external cancel: animation => unit = "cancel"
