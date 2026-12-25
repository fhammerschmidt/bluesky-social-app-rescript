let unstableProfileViewCacheQueryKeyRoot = "unstableProfileViewCache"

let unstableProfileViewCacheQueryKey = didOrHandle => [
  unstableProfileViewCacheQueryKeyRoot,
  didOrHandle,
]

// Keep the original open profile object under both raw string keys.
let unstableCacheProfileView = (queryClient, profile) => {
  ReactQuery.setQueryData(
    queryClient,
    unstableProfileViewCacheQueryKey(ProfileModeration.handle(profile)),
    profile,
  )->ignore
  ReactQuery.setQueryData(
    queryClient,
    unstableProfileViewCacheQueryKey(ProfileModeration.did(profile)),
    profile,
  )->ignore
}

type cache = {getUnstableProfile: string => Nullable.t<ProfileModeration.view>}

let useUnstableProfileViewCache = () => {
  let qc = ReactQuery.useQueryClient()
  let getUnstableProfile = React.useCallback1(
    didOrHandle => ReactQuery.getQueryData(qc, unstableProfileViewCacheQueryKey(didOrHandle)),
    [qc],
  )
  {getUnstableProfile: getUnstableProfile}
}
