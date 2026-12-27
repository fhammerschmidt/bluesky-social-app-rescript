module Row: {
  @react.component
  let make: (~children: React.element, ~gap: float=?, ~style: NativeStyle.t=?) => React.element
}

module Col: {
  @react.component
  let make: (~children: React.element, ~width: float=?, ~style: NativeStyle.t=?) => React.element
}
