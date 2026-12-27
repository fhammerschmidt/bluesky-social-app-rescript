type props = {size: float, borderWidth: float, borderColor: string, color: string, progress: float}

module Circle = {
  @module("react-native-progress") external make: React.component<props> = "Circle"
}

module Pie = {
  @module("react-native-progress") external make: React.component<props> = "Pie"
}

module UnfilledCircle = {
  type props = {
    progress: float,
    color: string,
    size: float,
    thickness: float,
    borderWidth: float,
    unfilledColor: string,
  }

  @module("react-native-progress") external make: React.component<props> = "Circle"
}
