module RichText = Bindings.RichText

let richTextToString = (rt, loose) => {
  let text = rt->RichText.text
  switch rt->RichText.facets {
  | Nullable.Value(facets) if facets->Array.length > 0 =>
    let result = ref("")
    for segment of rt->RichText.segments {
      let matched = switch segment->RichText.segmentLink {
      | Nullable.Value(link) if Bindings.JsValue.isTruthy(link) =>
        LexiconBindings.asMatch(LexiconBindings.link, link)
      | _ => Nullable.undefined
      }
      switch matched {
      | Nullable.Value(link) =>
        let text = segment->RichText.segmentText
        let href = link.uri->RescriptAtproto.Identifiers.uriToString
        let requiresWarning = UrlHelpers.linkRequiresWarning(href, text)
        result := result.contents ++ (!requiresWarning ? href : loose ? `[${text}](${href})` : text)
      | _ => result := result.contents ++ segment->RichText.segmentText
      }
    }
    result.contents
  | _ => text
  }
}
