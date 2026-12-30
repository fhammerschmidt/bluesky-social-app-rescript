type event<'payload> = string

@inline let initialized: event<AppMetricPayloads.initialized> = "init"
@inline let experimentViewed: event<AppMetricPayloads.experimentViewed> = "experiment:viewed"
@inline let featureViewed: event<AppMetricPayloads.featureViewed> = "feature:viewed"
@inline let stateBackground: event<AppMetricPayloads.empty> = "state:background"
@inline let stateForeground: event<AppMetricPayloads.empty> = "state:foreground"
@inline let routerNavigate: event<AppMetricPayloads.routerNavigate> = "router:navigate"

@inline
let deepLinkReferrerReceived: event<
  AppMetricPayloads.deepLinkReferrerReceived,
> = "deepLink:referrerReceived"

@inline let navClick: event<AppMetricPayloads.navClick> = "nav:click"
