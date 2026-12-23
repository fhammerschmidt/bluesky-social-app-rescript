module RichText = Bindings.RichText

let enforceLen = (str, len, ellipsis, mode) => {
  let str = str->Nullable.toOption->Option.getOr("")
  if str->String.length->Int.toFloat > len {
    if ellipsis->Option.getOr(false) {
      switch mode->Option.getOr("end") {
      | "end" => str->Bindings.JsString.slice(0., len) ++ "…"
      | "middle" =>
        let half = Math.floor(len /. 2.)
        str->Bindings.JsString.slice(0., half) ++ "…" ++ str->Bindings.JsString.sliceFrom(-.half)
      | _ => str->Bindings.JsString.slice(0., len)
      }
    } else {
      str->Bindings.JsString.slice(0., len)
    }
  } else {
    str
  }
}

@instanceOf("RichText")
type richText = private RichText.t

@unboxed
type lengthText = String(string) | RichText(richText)

type lengthProps = {text: lengthText, maxCount: float}

let isOverMaxGraphemeCount = (props: lengthProps) =>
  switch props.text {
  | String(text) => text->Bindings.Grapheme.count->Int.toFloat > props.maxCount
  | RichText(text) =>
    (text :> RichText.t)->RichTextManip.shortenLinks->RichText.graphemeLength->Int.toFloat >
      props.maxCount
  }

let countLines = str =>
  switch str->Nullable.toOption {
  | Some(str) if str !== "" => str->String.match(/\n/g)->Option.mapOr(0, Array.length)
  | _ => 0
  }

// Preserve raw from:me operators, only normalizing smart quotes.
let augmentSearchQuery = query => query->String.replaceAllRegExp(/[“”]/g, "\"")
