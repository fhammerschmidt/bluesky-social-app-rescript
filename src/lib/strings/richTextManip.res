module RichText = Bindings.RichText

let hasFacets = rt =>
  switch rt->RichText.facets {
  | Nullable.Value(facets) => facets->Array.length > 0
  | _ => false
  }

let shortenLinks = rt => {
  if !hasFacets(rt) {
    rt
  } else {
    let rt = rt->RichText.clone
    switch rt->RichText.facets {
    | Nullable.Value(facets) =>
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
        let url = rt->RichText.unicodeText->RichText.slice(byteStart, byteEnd)
        let shortened = RichText.unicode(UrlHelpers.toShortUrl(url))
        rt->RichText.insert(byteStart, shortened->RichText.utf16)->ignore
        facet.index.byteStart = byteStart
        facet.index.byteEnd = byteStart +. shortened->RichText.length
        rt
        ->RichText.delete(
          byteStart +. shortened->RichText.length,
          byteEnd +. shortened->RichText.length,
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
    let rt = rt->RichText.clone
    switch rt->RichText.facets {
    | Nullable.Value(facets) =>
      let filtered = facets->Array.filter(facet => {
        let mention = LexiconBindings.findType(LexiconBindings.mention, facet.features)
        switch mention {
        | Nullable.Value(mention) => Bindings.JsValue.isTruthy(mention.did)
        | _ => true
        }
      })
      rt->RichText.setFacets(filtered)
    | _ => ()
    }
    rt
  }
}
