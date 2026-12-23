module RichText = Bindings.RichText
type groups = {domain?: string}
@get external groups: RegExp.Result.t => option<groups> = "groups"

let iterateUris = (str, emit) => {
  let re = RichText.urlRegex
  while true {
    switch re->RegExp.exec(str) {
    | None => break
    | Some(match_) =>
      switch match_->Array.getUnsafe(2) {
      | None => continue
      | Some(rawUri) =>
        let uri = if rawUri->String.startsWith("http") {
          Some(rawUri)
        } else {
          switch match_->groups->Option.flatMap(groups => groups.domain) {
          | Some(domain) if domain != "" && UrlHelpers.isValidDomain(domain) =>
            Some("https://" ++ rawUri)
          | _ => None
          }
        }
        switch uri {
        | None => continue
        | Some(uri) =>
          let from = str->String.indexOfFrom(rawUri, match_->RegExp.Result.index)
          let to = ref(from + rawUri->String.length)
          let uri = ref(uri)

          // Preserve the original trailing punctuation and unmatched parenthesis rules.
          if /[.,;!?]$/->RegExp.test(uri.contents) {
            uri.contents = uri.contents->String.slice(~start=0, ~end=-1)
            to.contents = to.contents - 1
          }
          if /[)]$/->RegExp.test(uri.contents) && !(uri.contents->String.includes("(")) {
            to.contents = to.contents - 1
          }
          emit(from, to.contents)
        }
      }
    }
  }
}

let \"LinkDecorator" = EditorDecorations.createMark("link-decorator", () => [
  EditorDecorations.createPlugin(iterateUris),
])

let extension = \"LinkDecorator"
