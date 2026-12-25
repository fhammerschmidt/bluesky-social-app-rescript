type interaction = {state: bool, onIn: unit => unit, onOut: unit => unit}

let useInteractionState = () => {
  let (state, setState) = Bindings.ReactState.useBoolState(false)
  let onIn = React.useCallback0(() => setState(true))
  let onOut = React.useCallback0(() => setState(false))
  React.useMemo3(() => {state, onIn, onOut}, (state, onIn, onOut))
}
