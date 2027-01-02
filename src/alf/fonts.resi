let computeFontScaleMultiplier: StorageKeys.fontScale => float
let getFontScale: unit => StorageKeys.fontScale
let setFontScale: StorageKeys.fontScale => unit
let getFontFamily: unit => StorageKeys.fontFamily
let setFontFamily: StorageKeys.fontFamily => unit
let applyFonts: (dict<unknown>, StorageKeys.fontFamily) => unit
type fontManifestHook = unit => (bool, Null.t<JsError.t>)
let \"DO_NOT_USE": fontManifestHook
