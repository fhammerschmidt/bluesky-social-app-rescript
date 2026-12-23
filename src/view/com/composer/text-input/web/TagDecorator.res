module RichText = Bindings.RichText

let iterateTags = (textContent, emit) => {
  let regex = RichText.tagRegex
  while true {
    switch regex->RegExp.exec(textContent) {
    | None => break
    | Some(match_) =>
      switch match_->Array.getUnsafe(2) {
      | Some(tag)
        if tag != "" &&
          tag->String.replaceRegExp(RichText.trailingPunctuationRegex, "")->String.length <= 64 =>
        let trailingPunc = switch tag->String.match(RichText.trailingPunctuationRegex) {
        | Some(result) => result->RegExp.Result.fullMatch
        | None => ""
        }
        let matchedString = match_->RegExp.Result.fullMatch
        let matchedFrom = match_->RegExp.Result.index + matchedString->String.indexOf(tag)
        let matchedTo = matchedFrom + (tag->String.length - trailingPunc->String.length)
        // The capture excludes the #, but the decoration includes it.
        emit(matchedFrom - 1, matchedTo)
      | _ => continue
      }
    }
  }

  // Cashtags use a fresh regex per text node, as in the original implementation.
  let cashtagRegex = RegExp.fromString(RichText.cashtagRegex->RegExp.source, ~flags="gu")
  while true {
    switch cashtagRegex->RegExp.exec(textContent) {
    | None => break
    | Some(match_) =>
      switch (match_->Array.getUnsafe(1), match_->Array.getUnsafe(2)) {
      | (Some(leading), Some(ticker)) if ticker != "" =>
        let matchedFrom = match_->RegExp.Result.index + leading->String.length
        let matchedTo = matchedFrom + 1 + ticker->String.length
        emit(matchedFrom, matchedTo)
      | _ => continue
      }
    }
  }
}

// The original tag plugin is a single module-level instance, unlike links.
let tagDecoratorPlugin = EditorDecorations.createPlugin(iterateTags)
let \"TagDecorator" = EditorDecorations.createMark("tag-decorator", () => [tagDecoratorPlugin])
let extension = \"TagDecorator"
