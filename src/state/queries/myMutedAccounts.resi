type page = {mutes: array<ProfileModeration.view>, cursor?: string}
let \"RQKEY": unit => array<string>
let useMyMutedAccountsQuery: unit => ReactQuery.infiniteQueryResult<page>
let findAllProfilesInQueryData: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
