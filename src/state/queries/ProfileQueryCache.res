type profiles = {profiles: array<ProfileModeration.view>}

let profileQueryKeyRoot = "profile"
let \"RQKEY" = did => [profileQueryKeyRoot, did]
let profilesQueryKeyRoot = "profiles"
let profilesQueryKey = handles => (profilesQueryKeyRoot, handles)

type family = Single | Many

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => [Single, Many]->Array.asIterable,
    family =>
      switch family {
      | Single =>
        NativeControl.flatMapGenerator(
          () =>
            queryClient
            ->ReactQuery.getQueriesData({queryKey: [profileQueryKeyRoot]})
            ->Array.asIterable,
          ((_, data)) =>
            switch data {
            | Nullable.Value(profile) if ProfileModeration.did(profile) === did =>
              [profile]->Array.asIterable
            | _ => []->Array.asIterable
            },
        )
      | Many =>
        NativeControl.flatMapGenerator(
          () =>
            queryClient
            ->ReactQuery.getQueriesData({queryKey: [profilesQueryKeyRoot]})
            ->Array.asIterable,
          ((_, data)) =>
            switch data {
            | Nullable.Value(data) =>
              NativeControl.flatMapGenerator(
                () => data.profiles->Array.asIterable,
                profile =>
                  (ProfileModeration.did(profile) === did ? [profile] : [])->Array.asIterable,
              )
            | _ => []->Array.asIterable
            },
        )
      },
  )

let findProfileQueryData = (queryClient, did) => queryClient->ReactQuery.getQueryData(\"RQKEY"(did))
