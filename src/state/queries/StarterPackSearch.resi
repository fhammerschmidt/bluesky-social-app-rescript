type page = {
  starterPacks: array<RescriptAtproto.StarterPackView.t<ProfileModeration.view>>,
  cursor?: string,
  hitsTotal?: float,
}

type options = {query: string, enabled?: bool, maintainData?: bool, limit?: float}
let \"RQKEY_ROOT": string
let \"RQKEY": (string, option<float>) => (string, string, option<float>)
let useStarterPackSearch: options => ReactQuery.infiniteQueryResult<page>
