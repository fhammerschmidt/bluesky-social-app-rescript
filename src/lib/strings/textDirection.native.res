type bidi

@module("bidi-js")
external bidiFactory: unit => bidi = "default"

@send
external getBidiCharTypeName: (bidi, string) => string = "getBidiCharTypeName"

let bidi = bidiFactory()

/**
 * Checks the first strong directional character, matching HTML dir="auto".
 */
let isRTLText = text => {
  let length = String.length(text)
  let rec check = index => {
    if index >= length {
      false
    } else {
      // Like JavaScript for...of, the lookup receives a whole Unicode code point.
      let next = switch text->String.codePointAt(index) {
      | Some(codePoint) if codePoint > 0xffff => index + 2
      | _ => index + 1
      }
      switch bidi->getBidiCharTypeName(text->String.slice(~start=index, ~end=next)) {
      | "R" | "AL" => true
      | "L" => false
      | _ => check(next)
      }
    }
  }
  check(0)
}
