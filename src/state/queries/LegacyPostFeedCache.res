module Types = LegacyPostFeedTypes

let root = PostFeedDescriptor.root
let key = (descriptor, params: option<Types.params>) => (root, descriptor, params->Option.getOr({}))

let entries = (client): array<(ReactQuery.queryKey, Nullable.t<Types.unselectedData>)> =>
  client->ReactQuery.getQueriesData({queryKey: [root]})

let feedItems = (entries: array<(ReactQuery.queryKey, Nullable.t<Types.unselectedData>)>, pick) =>
  NativeControl.flatMapGenerator(
    () => entries->Array.asIterable,
    ((_, data)) =>
      switch data {
      | Nullable.Value(data) if JsValue.isTruthy(data.Types.pages) =>
        NativeControl.flatMapGenerator(
          () => data.pages->Array.asIterable,
          page => NativeControl.flatMapGenerator(() => page.feed->Array.asIterable, pick),
        )
      | _ => []->Array.asIterable
      },
  )

let findAllPostsInQueryData = (client, uri) =>
  NativeControl.generate(() => {
    let atUri = RescriptAtproto.AtUri.make(uri)
    feedItems(entries(client), FeedItemLookup.postsInItem(atUri, ...))
  })

let findPostNumberingInQueryData = (client, uri) => {
  let atUri = RescriptAtproto.AtUri.make(uri)
  let result = ref(None)
  for entry of entries(client)->Array.asIterable {
    let (_, data) = entry
    switch data {
    | Nullable.Value(data) if JsValue.isTruthy(data.Types.pages) =>
      for page of data.pages->Array.asIterable {
        for slice of FeedSlice.createSlices(page.feed)->Array.asIterable {
          for item of slice.FeedSlice.items->Array.asIterable {
            switch item.postNumbering {
            | Some(numbering) if QueryPostViews.matchesPost(atUri, item.post) =>
              result := Some(numbering)
              break
            | _ => ()
            }
          }
          if result.contents !== None {
            break
          }
        }
        if result.contents !== None {
          break
        }
      }
    | _ => ()
    }
    if result.contents !== None {
      break
    }
  }
  result.contents
}

let findAllProfilesInQueryData = (client, did) =>
  NativeControl.generate(() => feedItems(entries(client), FeedItemLookup.profilesInItem(did, ...)))

let isFeedPostSlice = value => {
  let raw = JsValue.toUnknown(value)
  JsValue.isTruthy(raw) &&
  typeof(raw) === #object &&
  JsObject.hasProperty(raw, "_isFeedPostSlice") &&
  JsValue.isTruthy(JsObject.get(raw, "_isFeedPostSlice"))
}
