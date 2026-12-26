@module("#/locale/helpers")
external code3ToCode2Strict: string => option<string> = "code3ToCode2Strict"

// TODO: Replace with expo-guess-language.
let guessLanguage = text => {
  let results = Lande.detect(text)
  // Only return high-confidence results.
  switch JsArray.getNullable(results, 0) {
  | Nullable.Value(first) if JsArray.pairSecond(first) > 0.97 =>
    switch code3ToCode2Strict(JsArray.pairFirst(first)) {
    | Some(language) => Null.make(language)
    | None => Null.null
    }
  | _ => Null.null
  }
}
