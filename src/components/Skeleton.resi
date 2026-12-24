type textProps = {style?: Bindings.NativeStyle.t, blend?: bool}
let \"Text": React.component<textProps>
let \"Block": React.component<textProps>

module TextLine: {
  let make: React.component<textProps>
}

module Box: {
  let make: React.component<textProps>
}

type circleProps = {
  children?: React.element,
  size: float,
  blend?: bool,
  style?: Bindings.NativeStyle.t,
}

let \"Circle": React.component<circleProps>

module Round: {
  let make: React.component<circleProps>
}

type pillProps = {size: float, blend?: bool, style?: Bindings.NativeStyle.t}
let \"Pill": React.component<pillProps>

module RoundedPill: {
  let make: React.component<pillProps>
}

type layoutProps = {children?: React.element, style?: Bindings.NativeStyle.t}
let \"Col": React.component<layoutProps>
let \"Row": React.component<layoutProps>

module Column: {
  let make: React.component<layoutProps>
}

module RowView: {
  let make: React.component<layoutProps>
}
