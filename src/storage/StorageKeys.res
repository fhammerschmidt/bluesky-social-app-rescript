// Each key carries the exact value type at the storage API boundary.
// The JS representation is still the original key string.
@unboxed
type fontScale =
  | @as("-2") MinusTwo
  | @as("-1") Smaller
  | @as("0") Default
  | @as("1") Larger
  | @as("2") PlusTwo

type fontFamily = [#system | #theme]
type sessionRecord = {id: string, lastEventAt?: float}
type pendingUpdate = {attemptedAt: float, channel: string, updateId: string}

type restrictedRegion = {
  @as("countryCode") country: string,
  @as("regionCode") region: option<string>,
}

type legacyGeolocation = {
  countryCode: option<string>,
  regionCode: option<string>,
  ageRestrictedGeos: array<restrictedRegion>,
  ageBlockedGeos: array<restrictedRegion>,
}

module Device: {
  type key<'value>
  let name: key<'value> => string
  let deviceId: key<string>
  let analyticsSession: key<sessionRecord>
  let fontScale: key<fontScale>
  let fontFamily: key<fontFamily>
  let lastNuxDialog: key<string>
  let geolocation: key<legacyGeolocation>
  let geolocationServiceResponse: key<GeolocationTypes.t>
  let deviceGeolocation: key<GeolocationTypes.t>
  let mergedGeolocation: key<GeolocationTypes.t>
  let trendingBetaEnabled: key<bool>
  let devMode: key<bool>
  let demoMode: key<bool>
  let activitySubscriptionsNudged: key<bool>
  let threadgateNudged: key<bool>
  let inviteFriendsFollowersPromoDismissed: key<bool>
  let appQrCardDismissedAt: key<float>
  let appQrCardInstallLogged: key<bool>
  let trendingWidgetInstalled: key<bool>
  let pendingOTAUpdate: key<pendingUpdate>
  let inviteFriendsThemeKey: key<Themes.key>
  let policyUpdateDebugOverride: key<bool>
  let policyUpdate202508: key<bool>
} = {
  type key<'value> = string
  let name = key => key
  let deviceId = "deviceId"
  let analyticsSession = "analyticsSession"
  let fontScale = "fontScale"
  let fontFamily = "fontFamily"
  let lastNuxDialog = "lastNuxDialog"
  let geolocation = "geolocation"
  let geolocationServiceResponse = "geolocationServiceResponse"
  let deviceGeolocation = "deviceGeolocation"
  let mergedGeolocation = "mergedGeolocation"
  let trendingBetaEnabled = "trendingBetaEnabled"
  let devMode = "devMode"
  let demoMode = "demoMode"
  let activitySubscriptionsNudged = "activitySubscriptionsNudged"
  let threadgateNudged = "threadgateNudged"
  let inviteFriendsFollowersPromoDismissed = "inviteFriendsFollowersPromoDismissed"
  let appQrCardDismissedAt = "appQrCardDismissedAt"
  let appQrCardInstallLogged = "appQrCardInstallLogged"
  let trendingWidgetInstalled = "trendingWidgetInstalled"
  let pendingOTAUpdate = "pendingOTAUpdate"
  let inviteFriendsThemeKey = "inviteFriendsThemeKey"
  let policyUpdateDebugOverride = "policyUpdateDebugOverride"
  let policyUpdate202508 = "PolicyUpdate202508"
}

module Account: {
  type key<'value>
  let name: key<'value> => string
  let searchTermHistory: key<array<string>>
  let searchAccountHistory: key<array<string>>
  let recentPostTopics: key<array<string>>
  let birthdateLastUpdatedAt: key<string>
  let lastSelectedHomeFeed: key<string>
  let recentGifs: key<array<GifPickerTypes.gif>>
  let isBetaUser: key<bool>
  let labelers: key<array<string>>
  let shareSheetHasChats: key<bool>
} = {
  type key<'value> = string
  let name = key => key
  let searchTermHistory = "searchTermHistory"
  let searchAccountHistory = "searchAccountHistory"
  let recentPostTopics = "recentPostTopics"
  let birthdateLastUpdatedAt = "birthdateLastUpdatedAt"
  let lastSelectedHomeFeed = "lastSelectedHomeFeed"
  let recentGifs = "recentGifs"
  let isBetaUser = "isBetaUser"
  let labelers = "labelers"
  let shareSheetHasChats = "shareSheetHasChats"
}
