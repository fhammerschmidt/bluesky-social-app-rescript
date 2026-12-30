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

// View an existing metric callback with a payload-polymorphic field. It is
// deliberately private to prevent callers manufacturing a partial context.
type sink = {metric: 'payload. (event<'payload>, 'payload) => unit}

@inline let accountLoggedIn: event<AccountMetricPayloads.loggedIn> = "account:loggedIn"
@inline let accountLoggedOut: event<AccountMetricPayloads.loggedOut> = "account:loggedOut"
@inline let accountCreateBegin: event<AppMetricPayloads.empty> = "account:create:begin"

@inline
let accountCreateSuccess: event<AccountMetricPayloads.signupMetrics> = "account:create:success"

@inline
let notificationsOpenApp: event<NotificationMetricPayloads.openApp> = "notifications:openApp"

@inline
let notificationsRequest: event<NotificationMetricPayloads.request> = "notifications:request"

@inline
let notificationsBundleExpand: event<
  NotificationMetricPayloads.bundleExpand,
> = "notifications:bundleExpand"

@inline
let notificationsTabDisplayed: event<
  NotificationMetricPayloads.tabDisplayed,
> = "notifications:tabDisplayed"

@inline
let notificationsRefresh: event<NotificationMetricPayloads.refresh> = "notifications:refresh"

@inline
let notificationsRefreshPillImpression: event<
  NotificationMetricPayloads.impression,
> = "notifications:refreshPill:impression"

@inline
let notificationsRefreshPillPress: event<
  NotificationMetricPayloads.press,
> = "notifications:refreshPill:press"

@inline
let notificationsRefreshPillHide: event<
  NotificationMetricPayloads.hide,
> = "notifications:refreshPill:hide"
