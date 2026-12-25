type dimensions = {height: float, width: float}
@module("react-native") @scope("Dimensions") external get: string => dimensions = "get"
@module("react-native") external useWindowDimensions: unit => dimensions = "useWindowDimensions"

type rect = {x: float, y: float, width: float, height: float}
