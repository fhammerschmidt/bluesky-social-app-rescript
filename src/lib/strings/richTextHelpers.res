let richTextToString = (rt, loose) => {
  let text = rt->SdkRichText.text
  switch rt->SdkRichText.facets {
  | Some(facets) if facets->Array.length > 0 =>
    let result = ref("")
    for segment of rt->SdkRichText.segments {
      let matched = switch segment->SdkRichText.segmentLink {
      | Some(link) if JsValue.isTruthy(link) => LexiconBindings.asMatch(LexiconBindings.link, link)
      | _ => Nullable.undefined
      }
      switch matched {
      | Nullable.Value(link) =>
        let text = segment->SdkRichText.segmentText
        let href = link.uri->RescriptAtproto.Identifiers.uriToString
        let requiresWarning = UrlHelpers.linkRequiresWarning(href, text)
        result := result.contents ++ (!requiresWarning ? href : loose ? `[${text}](${href})` : text)
      | _ => result := result.contents ++ segment->SdkRichText.segmentText
      }
    }
    result.contents
  | _ => text
  }
}
