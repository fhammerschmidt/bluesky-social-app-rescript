type page = {blocks: array<ProfileModeration.view>, cursor?: string}
let \"RQKEY": unit => array<string>
let useMyBlockedAccountsQuery: unit => ReactQuery.infiniteQueryResult<page>
let findAllProfilesInQueryData: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
