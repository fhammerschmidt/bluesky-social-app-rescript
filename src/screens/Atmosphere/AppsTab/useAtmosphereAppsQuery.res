type card<'id, 'title> = {
  id: 'id,
  title: 'title,
  description?: string,
  logo?: string,
  banner?: string,
  url?: string,
  category?: string,
  overlayColor?: string,
  profile: Nullable.t<ProfileModeration.view>,
}

type app = card<string, string>
type response = {apps: array<card<option<string>, option<string>>>}
type params = {category?: [#featured]}
type keyArgs = {did: Nullable.t<string>}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getAtmosphereApps: RescriptAtproto.Client.method<params, response> = "getAtmosphereApps"

let useAtmosphereAppsQueryRoot = "useAtmosphereAppsQuery"
let featuredQueryRoot = "useAtmosphereFeaturedAppsQuery"

// The SDK response is open. Retain the original validated card, including
// fields not described by this view, rather than rebuilding the record.
external renderableCards: array<card<option<string>, option<string>>> => array<app> = "%identity"

let selectApps = (data: response) =>
  data.apps
  ->Array.filter(card => JsValue.isTruthy(card.id) && JsValue.isTruthy(card.title))
  ->renderableCards

let useAppsQuery = (root, params) => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useSelectedRetrySignalQuery({
    queryKey: StructuredQueryKey.createQueryKey(
      root,
      {did: RescriptAtproto.Client.did(client)},
      None,
    ),
    retry: 1,
    queryFn: ({signal}) =>
      RescriptAtproto.Client.callWithSignal(client, getAtmosphereApps, params, {signal: signal}),
    select: selectApps,
  })
}

let useAtmosphereAppsQuery = () => useAppsQuery(useAtmosphereAppsQueryRoot, {})
let useAtmosphereFeaturedAppsQuery = () => useAppsQuery(featuredQueryRoot, {category: #featured})
