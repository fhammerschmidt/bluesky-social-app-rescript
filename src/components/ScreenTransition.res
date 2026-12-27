type props = {
  direction: [#Forward | #Backward],
  style?: NativeStyle.t,
  children: React.element,
  enabledWeb?: bool,
}

@react.componentWithProps
let make = ({direction, ?style, children, ?enabledWeb}: props) => {
  // Preserve the original production React Compiler's independent builder
  // caches: generated JS otherwise reconstructs every builder on rerender.
  let entering = React.useMemo1(
    () =>
      (
        direction == #Forward ? Reanimated.slideInRight : Reanimated.slideInLeft
      )->Reanimated.easeBuilder(Reanimated.out(Reanimated.exp)),
    [direction],
  )
  let webEntering = React.useMemo1(() =>
    switch enabledWeb {
    | Some(true) => Some(Reanimated.duration(Reanimated.fadeIn, 90.))
    | _ => None
    }
  , [enabledWeb])
  let exiting = React.useMemo0(() => Reanimated.duration(Reanimated.fadeOut, 90.))
  let webExiting = React.useMemo1(() =>
    switch enabledWeb {
    | Some(true) => Some(Reanimated.duration(Reanimated.fadeOut, 90.))
    | _ => None
    }
  , [enabledWeb])
  <Reanimated.OptionalTransitionView
    entering={AppEnv.isWeb ? webEntering : Some(entering)}
    exiting={AppEnv.isWeb ? webExiting : Some(exiting)}
    ?style
  >
    {children}
  </Reanimated.OptionalTransitionView>
}

let \"ScreenTransition" = make
