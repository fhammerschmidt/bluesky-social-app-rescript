module Item = AutocompleteItemTypes
module Profile = ProfileModeration

type input = {@as("type") kind: Item.kind, query: string, limit?: float, showSearchFallback?: bool}
type result = {query: string, items: array<Item.t>, isFetching: bool}
type queryKey = {@as("type") kind: Item.kind, query: string}

@unboxed type returned = Immediate(array<Item.t>) | Pending(JsPromise.nativePromise<array<Item.t>>)

external nativePromise: promise<array<Item.t>> => JsPromise.nativePromise<array<Item.t>> =
  "%identity"

external adopt: (unit => promise<returned>) => unit => promise<array<Item.t>> = "%identity"

let useAutocomplete = ({kind, query: q, ?limit, ?showSearchFallback}: input) => {
  let client = SessionContexts.useAppviewClient()
  let moderationOpts = ModerationOptions.useModerationOpts()
  let emojiSearch = EmojiSearch.useEmojiSearch()
  // The original queryFn normalizes the render-local query captured by its selector.
  let queryText = ref(q)
  let query = ReactQuery.useSelectedPreviousStaleQuery({
    selectedPreviousStaleTime: ActorAutocompletePolicy.oneMinute,
    selectedPreviousKey: ("autocomplete", ({kind, query: queryText.contents}: queryKey)),
    selectedPreviousRun: adopt(async () => {
      let limit = JsValue.isTruthy(limit) ? limit->Option.getUnsafe : 8.
      switch kind {
      | #profile =>
        if JsValue.isTruthy(queryText.contents) {
          queryText := ActorAutocompletePolicy.normalizedPrefix(queryText.contents)
          let data = await client->RescriptAtproto.Client.call(
            ActorAutocompletePolicy.search,
            {q: queryText.contents, limit},
          )
          Immediate(
            ActorAutocompletePolicy.actorsOf(data)->Array.map(profile => Item.Profile({
              key: Profile.did(profile),
              value: "@" ++ Profile.handle(profile),
              profile,
            })),
          )
        } else {
          Immediate([])
        }
      | #emoji => Pending(nativePromise(emojiSearch(queryText.contents, Some(limit))))
      | #tag | #search => Immediate([])
      }
    }),
    selectedPreviousSelect: React.useCallback2(items => {
      let seen = Set.make()
      let result = []
      for item of items->Array.asIterable {
        let key = Item.key(item)
        if !(seen->Set.has(key)) {
          seen->Set.add(key)
          switch item {
          | Profile({profile}) =>
            if (
              ActorAutocompletePolicy.allowProfile(
                profile,
                queryText.contents,
                moderationOpts->Option.getOr(ActorAutocompletePolicy.defaultModerationOpts),
              )
            ) {
              result->Array.push(item)->ignore
            }
          | _ => result->Array.push(item)->ignore
          }
        }
      }
      result
    }, (queryText.contents, moderationOpts)),
    selectedPreviousPlaceholder: ReactQuery.keepLatestData,
  })
  let items = React.useMemo3(() =>
    switch query.data {
    | Nullable.Value(data) =>
      let results = Array.fromIterable(data->Array.asIterable)
      if JsValue.isTruthy(showSearchFallback) && JsValue.isTruthy(queryText.contents) {
        results
        ->Array.unshift(
          Item.Search({key: "search-" ++ queryText.contents, value: queryText.contents}),
        )
        ->ignore
      }
      results
    | _ => []
    }
  , (query.data, showSearchFallback, queryText.contents))
  {query: queryText.contents, items, isFetching: query.isFetching}
}
