type props = {size: float, borderWidth: float, borderColor: string, color: string, progress: float}

module Circle = {
  @module("react-native-progress") external make: React.component<props> = "Circle"
}

module Pie = {
  @module("react-native-progress") external make: React.component<props> = "Pie"
}
