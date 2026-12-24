let unstableProfileViewCacheQueryKeyRoot = "unstableProfileViewCache"

let unstableProfileViewCacheQueryKey = didOrHandle => [
  unstableProfileViewCacheQueryKeyRoot,
  didOrHandle,
]

// Keep the original open profile object under both raw string keys.
let unstableCacheProfileView = (queryClient, profile) => {
  Bindings.ReactQuery.setQueryData(
    queryClient,
    unstableProfileViewCacheQueryKey(Bindings.ProfileModeration.handle(profile)),
    profile,
  )->ignore
  Bindings.ReactQuery.setQueryData(
    queryClient,
    unstableProfileViewCacheQueryKey(Bindings.ProfileModeration.did(profile)),
    profile,
  )->ignore
}

type cache = {getUnstableProfile: string => Nullable.t<Bindings.ProfileModeration.view>}

let useUnstableProfileViewCache = () => {
  let qc = Bindings.ReactQuery.useQueryClient()
  let getUnstableProfile = React.useCallback1(
    didOrHandle =>
      Bindings.ReactQuery.getQueryData(qc, unstableProfileViewCacheQueryKey(didOrHandle)),
    [qc],
  )
  {getUnstableProfile: getUnstableProfile}
}
