type dimensions = {height: float, width: float}
@module("react-native") @scope("Dimensions") external get: string => dimensions = "get"
@module("react-native") external useWindowDimensions: unit => dimensions = "useWindowDimensions"

type rect = {x: float, y: float, width: float, height: float}

type subscription

@module("react-native") @scope("Dimensions")
external addEventListener: (string, unit => unit) => subscription = "addEventListener"

@send external remove: subscription => unit = "remove"

type windowChange = {window: dimensions}

@module("react-native") @scope("Dimensions")
external addWindowChangeListener: (@as("change") _, windowChange => unit) => subscription =
  "addEventListener"

@get external fontScale: dimensions => float = "fontScale"
type fontScaleChange = {@as("window") windowDimensions?: dimensions}

@module("react-native") @scope("Dimensions")
external addFontScaleListener: (@as("change") _, fontScaleChange => unit) => subscription =
  "addEventListener"
