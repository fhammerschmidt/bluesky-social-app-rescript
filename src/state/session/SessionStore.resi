type t = {
  getState: unit => SessionReducerTypes.state,
  subscribe: (unit => unit) => unit => unit,
  dispatch: SessionReducerTypes.action => unit,
}

let make: unit => t
