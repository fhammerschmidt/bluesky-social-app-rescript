let webFontFamilies = "system-ui, -apple-system, BlinkMacSystemFont, \"Segoe UI\", Roboto, Helvetica, Arial, sans-serif, \"Apple Color Emoji\", \"Segoe UI Emoji\""

let factor = 0.0625

let fontScaleMultipliers = dict{
  "-2": 1.0 - factor,
  "-1": 1.0 - factor,
  "0": 1.0,
  "1": 1.0 + factor,
  "2": 1.0 + factor,
}

// The nominal font-scale cases all have explicit string representations.
@get_index external multiplier: (dict<float>, StorageKeys.fontScale) => float = ""
let computeFontScaleMultiplier = scale => multiplier(fontScaleMultipliers, scale)

let getFontScale = () =>
  Storage.Device.getNullable(StorageKeys.Device.fontScale)
  ->Nullable.toOption
  ->Option.getOr(StorageKeys.Default)

let setFontScale = scale => Storage.Device.set(StorageKeys.Device.fontScale, scale)

let getFontFamily = () =>
  switch Storage.Device.get(StorageKeys.Device.fontFamily) {
  | Some(family) if JsValue.isTruthy(family) => family
  | _ => #theme
  }

let setFontFamily = family => Storage.Device.set(StorageKeys.Device.fontFamily, family)

@get external fontStyle: dict<unknown> => option<string> = "fontStyle"
@get external fontFamily: dict<unknown> => option<string> = "fontFamily"
@get @return(nullable) external fontVariant: dict<unknown> => option<array<string>> = "fontVariant"

let setFamily = (style, family) => Dict.set(style, "fontFamily", JsValue.toUnknown(family))

let applyFonts = (style, family: StorageKeys.fontFamily) => {
  switch family {
  | #theme =>
    let italic = switch fontStyle(style) {
    | Some("italic") => true
    | _ => false
    }
    let inter = if AppEnv.isAndroid {
      let weight = switch Dict.get(style, "fontWeight") {
      | Some(weight) if JsValue.isTruthy(weight) => JsValue.toString(weight)
      | _ => "400"
      }
      let regular = switch weight {
      | "500" => "Inter-Medium"
      | "600" => "Inter-SemiBold"
      | "700" | "800" | "900" => "Inter-Bold"
      | _ => "Inter-Regular"
      }
      let inter = if italic {
        regular == "Inter-Regular" ? "Inter-Italic" : regular ++ "Italic"
      } else {
        regular
      }
      // These standard properties break custom Android font styling.
      setFamily(style, inter)
      Dict.delete(style, "fontWeight")
      Dict.delete(style, "fontStyle")
      inter
    } else {
      let inter = italic ? "InterVariableItalic" : "InterVariable"
      setFamily(style, inter)
      inter
    }
    if AppEnv.isWeb {
      setFamily(style, inter ++ ", " ++ webFontFamilies)
    }
    let variants = switch fontVariant(style) {
    | Some(variants) if JsValue.isTruthy(variants) => variants
    | _ => []
    }
    let variants =
      variants->Array.concat(AppEnv.isWeb ? ["no-contextual", "unicode"] : ["no-contextual"])
    Dict.set(style, "fontVariant", JsValue.toUnknown(variants))
  | #system =>
    if AppEnv.isWeb {
      let family = switch fontFamily(style) {
      | Some(family) if JsValue.isTruthy(family) => family
      | _ => webFontFamilies
      }
      setFamily(style, family)
    }
    Dict.set(style, "letterSpacing", JsValue.toUnknown(0.25))
  }
}

// Expo statically extracts the literal require calls in the existing
// platform-specific font manifest modules; keep those actual function values.
type fontManifestHook

@module("#/alf/util/unusedUseFonts")
external unusedFonts: fontManifestHook = "DO_NOT_USE"

let \"DO_NOT_USE" = unusedFonts
