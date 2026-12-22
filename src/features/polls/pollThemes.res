// `default` keeps the standard design-system colors.
type customTheme = [#red | #pink | #orange | #green | #blue | #purple]
type theme = [#default | customTheme]

type colors = {
  // Brand color for swatches and the dark-mode wash.
  strong: string,
  // Light-mode wash behind unselected results.
  tint: string,
  // Selected fill in every mode; white text passes 4.5:1.
  icon: string,
  // Text and outlines in dim/dark mode.
  bright: string,
  // Add-option pill: strong at 15% over tint.
  buttonBg: string,
  buttonBgPressed: string,
}

let pollThemes: array<customTheme> = [#red, #pink, #orange, #green, #blue, #purple]

let pollThemeColors: dict<colors> = dict{
  "red": {
    strong: "#F2224C",
    tint: "#FBE8EA",
    icon: "#D40D35",
    bright: "#F43F63",
    buttonBg: "#FACAD2",
    buttonBgPressed: "#F9BCC7",
  },
  "pink": {
    strong: "#EC4899",
    tint: "#FBEBF3",
    icon: "#CF1671",
    bright: "#EC4899",
    buttonBg: "#F9D3E5",
    buttonBgPressed: "#F8C7DF",
  },
  "orange": {
    strong: "#F26022",
    tint: "#FBEDE7",
    icon: "#C1420B",
    bright: "#F26022",
    buttonBg: "#FAD8C9",
    buttonBgPressed: "#F9CEBC",
  },
  "green": {
    strong: "#09B35E",
    tint: "#EAF6ED",
    icon: "#068043",
    bright: "#09B35E",
    buttonBg: "#C8ECD8",
    buttonBgPressed: "#B8E7CE",
  },
  "blue": {
    strong: "#006AFF",
    tint: "#E6EDFE",
    icon: "#0062EB",
    bright: "#2982FF",
    buttonBg: "#C4D9FE",
    buttonBgPressed: "#B3D0FE",
  },
  "purple": {
    strong: "#8679FC",
    tint: "#F0EFFE",
    icon: "#6251FB",
    bright: "#8679FC",
    buttonBg: "#E0DDFE",
    buttonBgPressed: "#D9D5FE",
  },
}

@val @scope("Object") external hasOwn: (dict<'a>, string) => bool = "hasOwn"

// Posted polls can carry unknown future theme names; fall back to default.
let getPollThemeColors = theme =>
  switch theme {
  | Some(theme) if Bindings.JsValue.isTruthy(theme) && hasOwn(pollThemeColors, theme) =>
    Some(pollThemeColors->Dict.getUnsafe(theme))
  | _ => None
  }

type shades = {line: string, fill: string}

let getPollThemeShades = (colors, isLight): shades => {
  line: isLight ? colors.icon : colors.bright,
  fill: colors.icon,
}

let toRgb = hex => {
  let n = hex->String.slice(~start=1)->Float.parseInt(~radix=16)->Float.toInt
  [
    n->Int.shiftRight(16)->Int.bitwiseAnd(255)->Int.toFloat,
    n->Int.shiftRight(8)->Int.bitwiseAnd(255)->Int.toFloat,
    n->Int.bitwiseAnd(255)->Int.toFloat,
  ]
}

// Solid #rrggbb color from fg at alpha over bg.
let compositeColor = (fg, alpha, bg) => {
  let f = toRgb(fg)
  let b = toRgb(bg)
  "#" ++
  f
  ->Array.mapWithIndex((c, i) =>
    Math.round(c *. alpha +. b->Array.getUnsafe(i) *. (1.0 -. alpha))
    ->Float.toString(~radix=16)
    ->String.padStart(2, "0")
  )
  ->Array.join("")
}

// WCAG relative luminance.
let luminance = hex => {
  let rgb =
    hex
    ->toRgb
    ->Array.map(c => {
      let s = c /. 255.0
      s <= 0.03928 ? s /. 12.92 : Math.pow((s +. 0.055) /. 1.055, ~exp=2.4)
    })
  0.2126 *. rgb->Array.getUnsafe(0) +.
  0.7152 *. rgb->Array.getUnsafe(1) +.
  0.0722 *. rgb->Array.getUnsafe(2)
}

let contrastRatio = (a, b) => {
  let a = luminance(a)
  let b = luminance(b)
  let (hi, lo) = a >= b ? (a, b) : (b, a)
  (hi +. 0.05) /. (lo +. 0.05)
}

// Lighten on dark backgrounds or darken on light backgrounds just enough
// to reach minimum contrast while keeping the hue.
let withContrast = (color, bg, min) => {
  let min = min->Option.getOr(4.5)
  let toward = luminance(bg) < 0.5 ? "#ffffff" : "#000000"
  let rec search = amount => {
    if amount <= 1.0 {
      let candidate = compositeColor(toward, amount, color)
      contrastRatio(candidate, bg) >= min ? candidate : search(amount +. 0.05)
    } else {
      toward
    }
  }
  search(0.0)
}
