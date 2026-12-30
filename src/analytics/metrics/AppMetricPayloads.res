// App lifecycle, feature evaluation and navigation metric payloads.
type empty = {}
type initialized = {initMs: float}
type experimentViewed = {experimentId: string, variationId: string}

type featureViewed = {
  featureId: string,
  featureResultValue: unknown,
  experimentId?: string,
  variationId?: string,
}

type routerNavigate = {from?: string}
type deepLinkReferrerReceived = {to: string, referrer: string, hostname: string}

type navItem = [
  | #home
  | #search
  | #atmosphere
  | #chat
  | #notifications
  | #profile
  | #feeds
  | #lists
  | #saved
  | #settings
  | #menu
]

type navSurface = [#bottomBar | #drawer | #drawerHeader | #topBar | #leftNav]
type navClick = {item: navItem, surface: navSurface}
