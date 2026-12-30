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
