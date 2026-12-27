// The public walkers are genuine lazy native generators. Reuse the native
// iterator control primitive and do not read a cache family until first next().
@get external cachedPages: ReactQuery.infiniteData<'page> => Nullable.t<array<'page>> = "pages"

let findPagedProfilesBy = (queryClient, root, did, items, profileOf) =>
  NativeControl.flatMapGenerator(
    () => {
      let queries: array<(ReactQuery.queryKey, Nullable.t<ReactQuery.infiniteData<'page>>)> =
        queryClient->ReactQuery.getQueriesData({queryKey: [root]})
      queries->Array.asIterable
    },
    ((_, data)) => {
      let pages = switch data {
      | Nullable.Value(data) =>
        switch cachedPages(data) {
        | Nullable.Value(pages) if JsValue.isTruthy(pages) => pages
        | _ => []
        }
      | _ => []
      }
      NativeControl.flatMapGenerator(
        () => pages->Array.asIterable,
        page =>
          NativeControl.flatMapGenerator(
            () => items(page)->Array.asIterable,
            item => {
              let profile = profileOf(item)
              (ProfileModeration.did(profile) === did ? [profile] : [])->Array.asIterable
            },
          ),
      )
    },
  )

let findPagedProfiles = (queryClient, root, did, profiles) =>
  findPagedProfilesBy(queryClient, root, did, profiles, profile => profile)
