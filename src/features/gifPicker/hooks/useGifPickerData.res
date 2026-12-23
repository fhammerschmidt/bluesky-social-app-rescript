module V = Bindings.JsValue
type options = {enabled?: bool}

let useGifPickerData = (query, options: option<options>) => {
  let enabled = options->Option.flatMap(options => options.enabled)->Option.getOr(true)
  let isSearching = query != ""
  let featured = Queries.useFeaturedGifsQuery(
    Nullable.make({Queries.enabled: enabled && !isSearching}),
  )
  let search = Queries.useGifSearchQuery(
    query,
    Nullable.make({Queries.enabled: enabled && isSearching}),
  )
  let active = isSearching ? search : featured
  dict{...active, "isSearching": V.toUnknown(isSearching)}
}
