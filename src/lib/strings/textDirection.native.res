let bidi = Bindings.BidiJs.create()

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
      switch bidi->Bindings.BidiJs.getBidiCharTypeName(
        text->String.slice(~start=index, ~end=next),
      ) {
      | "R" | "AL" => true
      | "L" => false
      | _ => check(next)
      }
    }
  }
  check(0)
}
