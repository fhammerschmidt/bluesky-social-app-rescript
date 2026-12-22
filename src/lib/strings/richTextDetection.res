type groups = {domain?: string}
@get external groups: RegExp.Result.t => option<groups> = "groups"

@unboxed
type linkable = Text(string) | Link({link: string})

let detectLinkables = text => {
  let re = /((^|\s|\()@[a-z0-9.-]*)|((^|\s|\()https?:\/\/[\S]+)|((^|\s|\()(?<domain>[a-z][a-z0-9]*(\.[a-z0-9]+)+)[\S]*)/gi
  let segments = []
  let start = ref(0)
  while true {
    switch re->RegExp.exec(text) {
    | None => break
    | Some(match_) =>
      let matchIndex = ref(match_->RegExp.Result.index)
      let matchValue = ref(match_->RegExp.Result.fullMatch)
      switch match_->groups->Option.flatMap(groups => groups.domain) {
      | Some(domain) if Bindings.JsValue.isTruthy(domain) && !UrlHelpers.isValidDomain(domain) =>
        continue
      | _ => ()
      }

      // Preserve the existing RN-compatible prefix skip and punctuation rules.
      if /\s|\(/->RegExp.test(matchValue.contents) {
        matchIndex := matchIndex.contents + 1
        matchValue := matchValue.contents->String.slice(~start=1)
      }
      if /[.,;!?]$/->RegExp.test(matchValue.contents) {
        matchValue := matchValue.contents->String.slice(~start=0, ~end=-1)
      }
      if /[)]$/->RegExp.test(matchValue.contents) && !(matchValue.contents->String.includes("(")) {
        matchValue := matchValue.contents->String.slice(~start=0, ~end=-1)
      }
      if start.contents != matchIndex.contents {
        segments->Array.push(
          Text(text->String.slice(~start=start.contents, ~end=matchIndex.contents)),
        )
      }
      segments->Array.push(Link({link: matchValue.contents}))
      start := matchIndex.contents + matchValue.contents->String.length
    }
  }
  if start.contents < text->String.length {
    segments->Array.push(Text(text->String.slice(~start=start.contents)))
  }
  segments
}
