type interaction = {state: bool, onIn: unit => unit, onOut: unit => unit}
let useInteractionState: unit => interaction
