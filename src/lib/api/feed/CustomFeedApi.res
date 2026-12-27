module Types = FeedApiTypes
module Client = RescriptAtproto.Client

type feedParams = {feed: string, limit?: float, cursor?: string}
type params = {client: Client.t, feedParams: feedParams, userInterests?: string}
type request = {params: feedParams, languages: string, signal: option<Abort.signal>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getFeed: Client.method<feedParams, Nullable.t<Types.page>> = "getFeed"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external getFeedPeek: Client.method<feedParams, Types.page> = "getFeed"

@module("#/lib/constants") external publicAppview: string = "PUBLIC_APPVIEW"

type topicPolicy = NoTopics | Topics(option<string>)

let headers = (feed, languages, topics) => {
  let headers = FeedRequestHeaders.createBskyFeedHeaders(feed)
  let headers = switch topics {
  | NoTopics => headers
  | Topics(interests) =>
    ObjectSpread.copyUpdate(headers, () => FeedRequestHeaders.createBskyTopicsHeader(interests))
  }
  ObjectSpread.copyUpdate(headers, () => dict{"Accept-Language": languages})
}

// Each Following architecture retains its own lazy direct-appview instance and
// its original device-session header policy. The direct host varies on language.
let createLoggedOutFetch = includeDeviceSessionHeaders => {
  let client = ref(None)
  let getClient = () =>
    switch client.contents {
    | Some(client) => client
    | None =>
      let direct = LexClient.createLexClient(
        Client.Factory.fromAgentConfig({service: publicAppview}),
        Some({includeDeviceSessionHeaders, validateResponse: false}),
      )
      client := Some(direct)
      direct
    }
  // Response errors fall through; transport, validation and raw failures reject.
  let getFeedOrNull = NativeControl.createPreparedAwaitRecovery(
    request => request,
    _ => None,
    (_, _) => (),
    request => {
      let client = getClient()
      client->Client.callWithSignalAndHeaders(
        getFeed,
        request.params,
        {
          signal: request.signal,
          headers: headers(request.params.feed, request.languages, NoTopics),
        },
      )
    },
    (_, data) => data->Nullable.toOption,
    (_, error) =>
      switch RescriptAtproto.XrpcError.fromRaw(JsValue.toUnknown(error)) {
      | Response(_) => None
      | _ => JsExn.throw(error)
      },
  )
  async (params, signal) => {
    let languages = LanguagePreferences.getAppLanguageAsContentLanguage()
    let data = await getFeedOrNull({params, languages, signal})
    switch data {
    | Some(data) if JsValue.isTruthy(data.feed) && data.feed->Array.length > 0 => Some(data)
    | _ => await getFeedOrNull({params, languages: "", signal})
    }
  }
}

let createApi = loggedOutFetch =>
  ({client, feedParams, ?userInterests}: params): Types.api => {
    peekLatest: async () => {
      let languages = LanguagePreferences.getContentLanguages()->Array.join(",")
      let {feed}: Types.page = await client->Client.callWithHeaders(
        getFeedPeek,
        Types.withLimit(feedParams, 1.0),
        {headers: headers(feedParams.feed, languages, NoTopics)},
      )
      feed->Array.get(0)
    },
    fetch: async ({cursor, limit, ?signal}) => {
      let languages = LanguagePreferences.getContentLanguages()->Array.join(",")
      let owned = FeedRequestHeaders.isBlueskyOwnedFeed(feedParams.feed)
      let params = Types.withPage(feedParams, cursor, limit)
      let data = if JsValue.isTruthy(Client.did(client)) {
        let result = await client->Client.callWithSignalAndHeaders(
          getFeed,
          params,
          {
            signal,
            headers: headers(feedParams.feed, languages, owned ? Topics(userInterests) : NoTopics),
          },
        )
        result->Nullable.toOption
      } else {
        await loggedOutFetch(params, signal)
      }
      switch data {
      | None => {feed: []}
      | Some({?cursor, feed}) => {
          ?cursor,
          feed: feed->Array.length->Int.toFloat > limit ? JsArray.slice(feed, 0.0, limit) : feed,
        }
      }
    },
  }

let make = createApi(createLoggedOutFetch(true))
let \"CustomFeedAPI" = make
let makeV2 = createApi(createLoggedOutFetch(false))
let \"FollowingV2CustomFeedAPI" = makeV2
