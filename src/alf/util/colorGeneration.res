let \"BLUE_HUE" = 211
// Keep the actual deprecated ALF function reference, not a wrapper.
type alfUtils = {alpha: (string, float) => string}
@module("@bsky.app/alf") external utils: alfUtils = "utils"
let transparentifyColor = utils.alpha

type rgb = {r: float, g: float, b: float}
type hsl = {h: float, s: float, l: float}
let clamp = (n, min, max) => Math.max(min, Math.min(max, n))
let hexPattern = /^([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/

// The original JS API returns null for an invalid color; the inner Option
// supports let unwrap without changing that public representation.
let hexToRgbOption = hex =>
  try {
    if typeof(Bindings.JsValue.toUnknown(hex)) != #string {
      None
    } else {
      let h = hex->String.startsWith("#") ? hex->String.slice(~start=1) : hex
      if !(hexPattern->RegExp.test(h)) {
        None
      } else {
        // 8-digit hex carries an alpha channel we ignore.
        let rgb = h->String.length == 8 ? h->String.slice(~start=0, ~end=6) : h
        let expanded =
          rgb->String.length == 3
            ? rgb->String.split("")->Array.map(c => c ++ c)->Array.join("")
            : rgb
        let num = expanded->Float.parseInt(~radix=16)->Float.toInt
        Some({
          r: num->Int.shiftRight(16)->Int.bitwiseAnd(255)->Int.toFloat,
          g: num->Int.shiftRight(8)->Int.bitwiseAnd(255)->Int.toFloat,
          b: num->Int.bitwiseAnd(255)->Int.toFloat,
        })
      }
    }
  } catch {
  | _ => None
  }

let hexToRgb = hex => hexToRgbOption(hex)->Null.fromOption

let rgbToHex = (r, g, b) => {
  let c = n => clamp(Math.round(n), 0.0, 255.0)
  // Match JS bitwise shifts for the red/green channels; the blue add remains
  // a JS number, including NaN for malformed inputs.
  let n =
    16777216.0 +.
    c(r)->Float.toInt->Int.shiftLeft(16)->Int.toFloat +.
    c(g)->Float.toInt->Int.shiftLeft(8)->Int.toFloat +.
    c(b)
  "#" ++ n->Float.toString(~radix=16)->String.slice(~start=1)
}

// WCAG relative luminance, with the original operation order.
let relativeLuminance = rgb => {
  let toLinear = channel => {
    let normalized = channel /. 255.0
    normalized <= 0.03928 ? normalized /. 12.92 : Math.pow((normalized +. 0.055) /. 1.055, ~exp=2.4)
  }
  0.2126 *. toLinear(rgb.r) +. 0.7152 *. toLinear(rgb.g) +. 0.0722 *. toLinear(rgb.b)
}

let contrastRatioOption = (hexA, hexB) => {
  // Both colors are parsed eagerly, as in the original implementation.
  let rgbA = hexToRgbOption(hexA)
  let rgbB = hexToRgbOption(hexB)
  let? Some(rgbA) = rgbA
  let? Some(rgbB) = rgbB
  let luminanceA = relativeLuminance(rgbA)
  let luminanceB = relativeLuminance(rgbB)
  let lighter = Math.max(luminanceA, luminanceB)
  let darker = Math.min(luminanceA, luminanceB)
  Some((lighter +. 0.05) /. (darker +. 0.05))
}

let contrastRatio = (hexA, hexB) => contrastRatioOption(hexA, hexB)->Null.fromOption

let rgbToHsl = (r, g, b): hsl => {
  let r = r /. 255.0
  let g = g /. 255.0
  let b = b /. 255.0
  let max = Math.maxMany([r, g, b])
  let min = Math.minMany([r, g, b])
  let l = (max +. min) /. 2.0
  let (h, s) = if max !== min {
    let d = max -. min
    let s = l > 0.5 ? d /. (2.0 -. max -. min) : d /. (max +. min)
    let h = if max === r {
      (g -. b) /. d +. (g < b ? 6.0 : 0.0)
    } else if max === g {
      (b -. r) /. d +. 2.0
    } else if max === b {
      (r -. g) /. d +. 4.0
    } else {
      0.0
    }
    (h /. 6.0, s)
  } else {
    (0.0, 0.0)
  }
  {h: h *. 360.0, s: s *. 100.0, l: l *. 100.0}
}

let hslToRgb = (h, s, l): rgb => {
  let h = h /. 360.0
  let s = s /. 100.0
  let l = l /. 100.0
  if s === 0.0 {
    let v = l *. 255.0
    {r: v, g: v, b: v}
  } else {
    let q = l < 0.5 ? l *. (1.0 +. s) : l +. s -. l *. s
    let p = 2.0 *. l -. q
    let f = t => {
      let t = t < 0.0 ? t +. 1.0 : t
      let t = t > 1.0 ? t -. 1.0 : t
      if t < 1.0 /. 6.0 {
        p +. (q -. p) *. 6.0 *. t
      } else if t < 1.0 /. 2.0 {
        q
      } else if t < 2.0 /. 3.0 {
        p +. (q -. p) *. (2.0 /. 3.0 -. t) *. 6.0
      } else {
        p
      }
    }
    {r: f(h +. 1.0 /. 3.0) *. 255.0, g: f(h) *. 255.0, b: f(h -. 1.0 /. 3.0) *. 255.0}
  }
}

let adjustLightness = (hex, delta) =>
  try {
    switch hexToRgbOption(hex) {
    | None => hex
    | Some(rgb) =>
      let hsl = rgbToHsl(rgb.r, rgb.g, rgb.b)
      let next = clamp(hsl.l +. delta, 0.0, 100.0)
      let out = hslToRgb(hsl.h, hsl.s, next)
      rgbToHex(out.r, out.g, out.b)
    }
  } catch {
  | _ => hex
  }

let lighten = (hex, amount) => adjustLightness(hex, amount)
let darken = (hex, amount) => adjustLightness(hex, -.amount)
