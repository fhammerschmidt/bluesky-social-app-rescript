// A typed event key is represented by its original string. The private
// constructor binds the key to its payload without allocating a wrapper.
type event<'payload> = private string

@inline("init") let initialized: event<AppMetricPayloads.initialized>
@inline("experiment:viewed") let experimentViewed: event<AppMetricPayloads.experimentViewed>
@inline("feature:viewed") let featureViewed: event<AppMetricPayloads.featureViewed>
@inline("state:background") let stateBackground: event<AppMetricPayloads.empty>
@inline("state:foreground") let stateForeground: event<AppMetricPayloads.empty>
@inline("router:navigate") let routerNavigate: event<AppMetricPayloads.routerNavigate>

@inline("deepLink:referrerReceived")
let deepLinkReferrerReceived: event<AppMetricPayloads.deepLinkReferrerReceived>

@inline("nav:click") let navClick: event<AppMetricPayloads.navClick>

type sink = private {metric: 'payload. (event<'payload>, 'payload) => unit}

@inline("account:loggedIn") let accountLoggedIn: event<AccountMetricPayloads.loggedIn>
@inline("account:loggedOut") let accountLoggedOut: event<AccountMetricPayloads.loggedOut>
@inline("account:create:begin") let accountCreateBegin: event<AppMetricPayloads.empty>

@inline("account:create:success")
let accountCreateSuccess: event<AccountMetricPayloads.signupMetrics>

@inline("notifications:openApp") let notificationsOpenApp: event<NotificationMetricPayloads.openApp>
@inline("notifications:request") let notificationsRequest: event<NotificationMetricPayloads.request>

@inline("notifications:bundleExpand")
let notificationsBundleExpand: event<NotificationMetricPayloads.bundleExpand>

@inline("notifications:tabDisplayed")
let notificationsTabDisplayed: event<NotificationMetricPayloads.tabDisplayed>

@inline("notifications:refresh") let notificationsRefresh: event<NotificationMetricPayloads.refresh>

@inline("notifications:refreshPill:impression")
let notificationsRefreshPillImpression: event<NotificationMetricPayloads.impression>

@inline("notifications:refreshPill:press")
let notificationsRefreshPillPress: event<NotificationMetricPayloads.press>

@inline("notifications:refreshPill:hide")
let notificationsRefreshPillHide: event<NotificationMetricPayloads.hide>

@inline("signup:nextPressed") let signupNextPressed: event<AuthMetricPayloads.nextPressed>
@inline("signup:backPressed") let signupBackPressed: event<AuthMetricPayloads.backPressed>
@inline("signup:captchaSuccess") let signupCaptchaSuccess: event<AppMetricPayloads.empty>
@inline("signup:captchaFailure") let signupCaptchaFailure: event<AuthMetricPayloads.captchaFailure>
@inline("signup:captchaSlow") let signupCaptchaSlow: event<AppMetricPayloads.empty>

@inline("signup:captchaBlockedLoad")
let signupCaptchaBlockedLoad: event<AuthMetricPayloads.captchaBlockedLoad>

@inline("signup:captchaBackPress")
let signupCaptchaBackPress: event<AuthMetricPayloads.captchaBackPress>

@inline("signup:attestTimeout") let signupAttestTimeout: event<AppMetricPayloads.empty>

@inline("signup:createAccountFailure")
let signupCreateAccountFailure: event<AuthMetricPayloads.createAccountFailure>

@inline("signup:fieldError") let signupFieldError: event<AuthMetricPayloads.fieldError>
@inline("signup:backgrounded") let signupBackgrounded: event<AuthMetricPayloads.backgrounded>
@inline("signup:handleTaken") let signupHandleTaken: event<AuthMetricPayloads.handleAvailability>

@inline("signup:handleAvailable")
let signupHandleAvailable: event<AuthMetricPayloads.handleAvailability>

@inline("signup:handleSuggestionSelected")
let signupHandleSuggestionSelected: event<AuthMetricPayloads.handleSuggestionSelected>

@inline("signin:hostingProviderPressed")
let signinHostingProviderPressed: event<AuthMetricPayloads.hostingProviderPressed>

@inline("signin:hostingProviderFailedResolution")
let signinHostingProviderFailedResolution: event<AppMetricPayloads.empty>

@inline("signin:success") let signinSuccess: event<AuthMetricPayloads.signinSuccess>
@inline("signin:backPressed") let signinBackPressed: event<AuthMetricPayloads.signinBackPressed>

@inline("signin:forgotPasswordPressed")
let signinForgotPasswordPressed: event<AppMetricPayloads.empty>

@inline("signin:passwordReset") let signinPasswordReset: event<AppMetricPayloads.empty>

@inline("signin:passwordResetSuccess")
let signinPasswordResetSuccess: event<AppMetricPayloads.empty>

@inline("signin:passwordResetFailure")
let signinPasswordResetFailure: event<AppMetricPayloads.empty>
