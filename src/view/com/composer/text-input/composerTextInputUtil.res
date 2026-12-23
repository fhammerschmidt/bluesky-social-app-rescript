module RichText = Bindings.RichText

type linkFacetMatch = {rt: RichText.t, facet: RichText.facet}

// Existing URL/domain heuristic. Preserve the original expression and policy.
// https://stackoverflow.com/questions/8667070/javascript-regular-expression-to-validate-url
// question credit Muhammad Imran Tariq https://stackoverflow.com/users/420613/muhammad-imran-tariq
// answer credit Christian David https://stackoverflow.com/users/967956/christian-david
let isValidUrlAndDomain = value =>
  /^(?:(?:(?:https?|ftp):)?\/\/)(?:\S+(?::\S*)?@)?(?:(?!(?:10|127)(?:\.\d{1,3}){3})(?!(?:169\.254|192\.168)(?:\.\d{1,3}){2})(?!172\.(?:1[6-9]|2\d|3[0-1])(?:\.\d{1,3}){2})(?:[1-9]\d?|1\d\d|2[01]\d|22[0-3])(?:\.(?:1?\d{1,2}|2[0-4]\d|25[0-5])){2}(?:\.(?:[1-9]\d?|1\d\d|2[0-4]\d|25[0-4]))|(?:(?:[a-z\u00a1-\uffff0-9]-*)*[a-z\u00a1-\uffff0-9]+)(?:\.(?:[a-z\u00a1-\uffff0-9]-*)*[a-z\u00a1-\uffff0-9]+)*(?:\.(?:[a-z\u00a1-\uffff]{2,})))(?::\d{2,5})?(?:[/?#]\S*)?$/i->RegExp.test(
    value,
  )

let textAfterUri = value =>
  value.rt->RichText.unicodeText->RichText.sliceFrom(value.facet.index.byteEnd)

let shouldSuggest = (suggestLinkImmediately, uri, nextMatch, prevDetectedUris, pastSuggestedUris) =>
  if !isValidUrlAndDomain(uri) || pastSuggestedUris->Set.has(uri) {
    false
  } else if suggestLinkImmediately {
    // Pasted or intent-prefilled links can be suggested immediately.
    true
  } else {
    switch prevDetectedUris->Map.get(uri) {
    | None => false // While typing, wait for the exact link to stabilize.
    | Some(prevMatch) =>
      let prev = textAfterUri(prevMatch)
      let next = textAfterUri(nextMatch)
      prev === next ||
      /^\s/m->RegExp.test(next) ||
      (/^[)]?[.,:;!?)](\s|$)/m->RegExp.test(prev) && /^[)]?[.,:;!?)]\s/m->RegExp.test(next))
    }
  }

let suggestLinkCardUri = (
  suggestLinkImmediately,
  nextDetectedUris,
  prevDetectedUris,
  pastSuggestedUris,
) => {
  let suggestedUris = Set.make()
  nextDetectedUris->Map.forEachWithKey((nextMatch, uri) => {
    if shouldSuggest(suggestLinkImmediately, uri, nextMatch, prevDetectedUris, pastSuggestedUris) {
      suggestedUris->Set.add(uri)
    }
  })
  // Removing a link makes it eligible for suggestions the next time it appears.
  pastSuggestedUris->Set.forEach(uri => {
    if !(nextDetectedUris->Map.has(uri)) {
      pastSuggestedUris->Set.delete(uri)->ignore
    }
  })
  if suggestedUris->Set.size > 0 {
    let uri = suggestedUris->Set.toArray->Array.getUnsafe(0)
    pastSuggestedUris->Set.add(uri)
    Some(uri)
  } else {
    None
  }
}
