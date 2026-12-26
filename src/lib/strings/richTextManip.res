let hasFacets = rt =>
  switch rt->SdkRichText.facets {
  | Some(facets) => facets->Array.length > 0
  | _ => false
  }

let shortenLinks = rt => {
  if !hasFacets(rt) {
    rt
  } else {
    let rt = rt->SdkRichText.clone
    switch rt->SdkRichText.facets {
    | Some(facets) =>
      for facet of facets {
        let isLink =
          facet.features
          ->Array.find(f => LexiconBindings.isType(LexiconBindings.link, f))
          ->Option.isSome
        if !isLink {
          continue
        }
        let byteStart = facet.index.byteStart
        let byteEnd = facet.index.byteEnd
        let url = rt->SdkRichText.unicodeText->SdkRichText.slice(byteStart, byteEnd)
        let shortened = SdkRichText.unicode(UrlHelpers.toShortUrl(url))
        rt->SdkRichText.insert(byteStart, shortened->SdkRichText.utf16)->ignore
        facet.index.byteStart = byteStart
        facet.index.byteEnd = byteStart +. shortened->SdkRichText.length
        rt
        ->SdkRichText.delete(
          byteStart +. shortened->SdkRichText.length,
          byteEnd +. shortened->SdkRichText.length,
        )
        ->ignore
      }
    | _ => ()
    }
    rt
  }
}

let stripInvalidMentions = rt => {
  if !hasFacets(rt) {
    rt
  } else {
    let rt = rt->SdkRichText.clone
    switch rt->SdkRichText.facets {
    | Some(facets) =>
      let filtered = facets->Array.filter(facet => {
        let mention = LexiconBindings.findType(LexiconBindings.mention, facet.features)
        switch mention {
        | Nullable.Value(mention) => JsValue.isTruthy(mention.did)
        | _ => true
        }
      })
      rt->SdkRichText.setFacets(filtered)
    | _ => ()
    }
    rt
  }
}
