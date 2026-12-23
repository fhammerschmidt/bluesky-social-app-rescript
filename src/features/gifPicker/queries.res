module Types = GifPickerTypes
module V = Bindings.JsValue
module Url = Bindings.Url
let \"RQKEY_ROOT" = "klipy-gif-service"
let \"RQKEY_FEATURED" = [\"RQKEY_ROOT", "featured"]
let \"RQKEY_SEARCH" = query => [\"RQKEY_ROOT", "search", query]
type page = {next: string, results: array<Types.gif>}
type pageParam = {pageParam: option<string>}

type queryOptions = {
  queryKey: array<string>,
  queryFn: pageParam => promise<page>,
  initialPageParam: option<string>,
  getNextPageParam: page => string,
  enabled: option<bool>,
  gcTime?: float,
}

// React Query adds fields over time. Keep its original open result object,
// with typed accessors for the fields actually consumed by the picker.
type result = dict<unknown>

@module("@tanstack/react-query")
external useInfiniteQuery: queryOptions => result = "useInfiniteQuery"

type data = {pages: array<page>}
@get external data: result => Nullable.t<data> = "data"
@get external fetchNextPage: result => unit => promise<unknown> = "fetchNextPage"
@get external isFetchingNextPage: result => bool = "isFetchingNextPage"
@get external hasNextPage: result => bool = "hasNextPage"
@get external error: result => unknown = "error"
@get external isPending: result => bool = "isPending"
@get external isError: result => bool = "isError"
@get external isSearching: result => bool = "isSearching"
@get external refetch: result => unit => promise<unknown> = "refetch"
@module("#/lib/constants") external featuredUrl: string => string = "GIF_KLIPY_FEATURED"
@module("#/lib/constants") external searchUrl: string => string = "GIF_KLIPY_SEARCH"
type platforms = {ios: string, android: string, @as("default") defaultValue: string}
@module("react-native") @scope("Platform") external select: platforms => string = "select"
type locale = {regionCode: Nullable.t<string>}

@module("expo-localization")
external getLocales: Nullable.t<unit => Nullable.t<array<Nullable.t<locale>>>> = "getLocales"

@new external makeEmptyParams: unit => Url.searchParams = "URLSearchParams"
@send external setParam: (Url.searchParams, string, string) => unit = "set"
@send external paramsString: Url.searchParams => string = "toString"
type response
type requestOptions = {method: [#GET], headers: dict<string>}
@val external fetch: (string, requestOptions) => promise<response> = "fetch"
@get external ok: response => bool = "ok"
@get external status: response => float = "status"
@send external json: response => promise<page> = "json"
@val external stringify: unknown => string = "String"

let createKlipyApi = urlFn =>
  async input => {
    let params = makeEmptyParams()
    params->setParam(
      "client_key",
      select({ios: "bluesky-ios", android: "bluesky-android", defaultValue: "bluesky-web"}),
    )
    params->setParam("limit", "30")
    params->setParam("contentfilter", "low")
    let locale =
      getLocales
      ->Nullable.toOption
      ->Option.flatMap(f => f()->Nullable.toOption)
      ->Option.flatMap(locales => locales->Array.get(0))
      ->Option.flatMap(Nullable.toOption)
    switch locale {
    | Some(locale) =>
      switch locale.regionCode {
      | Nullable.Value(regionCode) if regionCode != "" =>
        params->setParam("locale", regionCode->String.toLowerCase)
      | _ => ()
      }
    | _ => ()
    }
    input
    ->Dict.toArray
    ->Array.forEach(((key, value)) =>
      switch value {
      | Some(value) => params->setParam(key, stringify(V.toUnknown(value)))
      | None => ()
      }
    )
    let res = await fetch(
      urlFn(params->paramsString),
      {method: #GET, headers: dict{"Content-Type": "application/json"}},
    )
    if !(res->ok) {
      JsError.make(
        `Failed to fetch KLIPY API (status ${Float.toString(res->status)})`,
      )->JsError.throw
    }
    let body = await res->json
    {next: body.next, results: body.results}
  }

let getTrendingGifs = createKlipyApi(featuredUrl)
let searchGifs = createKlipyApi(searchUrl)
type options = {enabled?: bool}

let useFeaturedGifsQuery = options =>
  useInfiniteQuery({
    queryKey: \"RQKEY_FEATURED",
    queryFn: ({pageParam}) => getTrendingGifs(dict{"pos": pageParam}),
    initialPageParam: None,
    getNextPageParam: lastPage => lastPage.next,
    enabled: options->Nullable.toOption->Option.flatMap(options => options.enabled),
    gcTime: 0.,
  })

let useGifSearchQuery = (query, options) =>
  useInfiniteQuery({
    queryKey: \"RQKEY_SEARCH"(query),
    queryFn: ({pageParam}) => searchGifs(dict{"q": Some(query), "pos": pageParam}),
    initialPageParam: None,
    getNextPageParam: lastPage => lastPage.next,
    enabled: Some(
      query != "" &&
        V.toUnknown(options->Nullable.toOption->Option.flatMap(options => options.enabled)) !==
          V.toUnknown(false),
    ),
  })
