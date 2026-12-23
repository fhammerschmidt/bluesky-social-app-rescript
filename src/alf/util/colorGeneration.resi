let \"BLUE_HUE": int
let transparentifyColor: (string, float) => string
type rgb = {r: float, g: float, b: float}
let hexToRgbOption: string => option<rgb>
let hexToRgb: string => Null.t<rgb>
let rgbToHex: (float, float, float) => string
let contrastRatioOption: (string, string) => option<float>
let contrastRatio: (string, string) => Null.t<float>
let lighten: (string, float) => string
let darken: (string, float) => string
