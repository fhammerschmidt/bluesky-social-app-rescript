type options = {sort?: ProfileRelationCache.sort}
let \"RQKEY": (string, option<ProfileRelationCache.sort>) => array<string>

let useProfileFollowersQuery: (
  option<string>,
  option<options>,
) => ReactQuery.infiniteQueryResult<ProfileRelationCache.followersPage>

let findAllProfilesInQueryData: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
