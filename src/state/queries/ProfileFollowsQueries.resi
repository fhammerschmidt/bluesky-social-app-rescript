type options = {limit?: float, sort?: ProfileRelationCache.sort}
let \"RQKEY": (string, option<ProfileRelationCache.sort>) => array<string>

let useProfileFollowsQuery: (
  option<string>,
  option<options>,
) => ReactQuery.infiniteQueryResult<ProfileRelationCache.followsPage>

let findAllProfilesInQueryData: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
