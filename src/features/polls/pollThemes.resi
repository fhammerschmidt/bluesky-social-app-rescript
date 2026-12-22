type customTheme = [#red | #pink | #orange | #green | #blue | #purple]
type theme = [#default | customTheme]

type colors = {
  strong: string,
  tint: string,
  icon: string,
  bright: string,
  buttonBg: string,
  buttonBgPressed: string,
}

type shades = {line: string, fill: string}
let pollThemes: array<customTheme>
let pollThemeColors: dict<colors>
let getPollThemeColors: option<string> => option<colors>
let getPollThemeShades: (colors, bool) => shades
let compositeColor: (string, float, string) => string
let contrastRatio: (string, string) => float
let withContrast: (string, string, option<float>) => string
