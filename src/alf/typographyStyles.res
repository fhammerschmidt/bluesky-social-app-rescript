module Ui = RescriptUi
module Style = NativeStyle

@get external fontSize: dict<unknown> => option<float> = "fontSize"
@get external lineHeight: dict<unknown> => option<float> = "lineHeight"

let normalizeTextStyles = (styles, {fontScale, fontFamily}: Ui.normalizeOptions) => {
  let normalized = Alf.flatten(styles)->JsObject.copy
  let baseSize = switch normalized->fontSize {
  | Some(size) if JsValue.isTruthy(size) => size
  | _ => Ui.atomFontSize(Alf.atoms->Dict.getUnsafe("text_md"))
  }
  let size = baseSize * fontScale
  normalized->Dict.set("fontSize", JsValue.toUnknown(size))
  switch normalized->lineHeight {
  | Some(height) if JsValue.isTruthy(height) =>
    if height <= 2. {
      normalized->Dict.set("lineHeight", JsValue.toUnknown(Math.round(size * height)))
    }
  | _ =>
    if !AppEnv.isNative {
      normalized->Dict.set("lineHeight", JsValue.toUnknown(size))
    }
  }
  Alf.applyFonts(normalized, fontFamily)
  normalized
}

let singleEmoji = RegExp.fromString(
  "^[\\p{Emoji_Presentation}\\p{Extended_Pictographic}\\uFE0F\\u200D]+$",
  ~flags="u",
)

let isOnlyEmoji = text => String.length(text) <= 15 && RegExp.test(singleEmoji, text)
