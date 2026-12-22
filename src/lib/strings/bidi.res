@module("#/env") external isWeb: bool = "IS_WEB"

let leftToRightEmbedding = "\u202A"
let popDirectionalFormatting = "\u202C"

/*
 * Force LTR directionality in a string.
 * https://www.unicode.org/reports/tr9/#Directional_Formatting_Characters
 *
 * On web, direction is isolated with CSS instead (direction: ltr + unicode-bidi:
 * isolate on the surrounding Text), so these invisible control characters are not
 * injected. Injecting them leaks the characters into the rendered text, where
 * they end up in copy-paste and break handle lookups in other apps and tools
 * (#8451). Native has no equivalent CSS, so the manual wrapping is kept there.
 */
let forceLTR = str =>
  if isWeb {
    str
  } else {
    leftToRightEmbedding ++ str ++ popDirectionalFormatting
  }
