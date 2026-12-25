let ease = (t: float, b: float, c: float, d: float) =>
  t === d ? b + c : c * (-Math.pow(2., ~exp=-10. * t / d) + 1.) + b

/** Exponential ease-out, returning a stop handle for the current frame. */
let tween = (start, end, duration) =>
  (cb, done) => {
    let ts = ref(None)
    let frame = ref(0.)
    let rec tick = last =>
      Bindings.Timer.requestFrame(t => {
        let startTime = switch ts.contents {
        | Some(value) if Bindings.JsValue.isTruthy(value) => value
        | _ =>
          ts := Some(t)
          t
        }
        let te = t - startTime
        let next = Math.round(ease(te, start, end - start, duration))
        if (end > start ? next < end && last <= end : next > end && last >= end) && te <= duration {
          frame := tick(next)
          cb(next)
        } else {
          cb(end)
          switch done->Nullable.fromOption->Nullable.toOption {
          | Some(done) => done()
          | _ => ()
          }
        }
      })
    frame := tick(start)
    () => Bindings.NativeView.cancelAnimationFrame(frame.contents)
  }
