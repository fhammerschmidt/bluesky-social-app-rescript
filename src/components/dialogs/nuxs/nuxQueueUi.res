@module("#/state/queries/nuxs/nuxQueries") @scope("Nux")
external editNux: string = "EditPostsAnnouncement"

@module("#/state/queries/nuxs/nuxQueries") @scope("Nux")
external groupNux: string = "GroupChatsAnnouncement"

type preferencesResult = {data: Nullable.t<NuxDialogUi.preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesResult = "usePreferencesQuery"

type profileOptions = {did: option<string>, staleTime: float}
type profileResult = {data: Nullable.t<NuxDialogUi.profile>}

@module("#/state/queries/profile")
external useProfileQuery: profileOptions => profileResult = "useProfileQuery"

@module("#/state/queries") @scope("STALE") external staleInfinity: float = "INFINITY"
type onboarding = {isActive: bool}
@module("#/state/shell") external useOnboardingState: unit => onboarding = "useOnboardingState"
@get external features: PostUi.analytics => NuxDialogUi.featureGates = "features"

@module("#/geolocation")
external useGeolocation: unit => InternationalTelephoneCodes.location = "useGeolocation"

type nux = {id: string, completed: bool}
type nuxsResult = {nuxs: Nullable.t<array<nux>>}
@module("#/state/queries/nuxs/nuxQueries") external useNuxs: unit => nuxsResult = "useNuxs"
type saveResult = {mutateAsync: NuxDialogUi.nuxSave => promise<unknown>}
@module("#/state/queries/nuxs/nuxQueries") external useSaveNux: unit => saveResult = "useSaveNux"
type resetResult = {mutate: array<string> => unit}

@module("#/state/queries/nuxs/nuxQueries")
external useResetNuxs: unit => resetResult = "useResetNuxs"

@module("#/logger") @scope("logger") external debug: string => unit = "debug"
type logData = {safeMessage: unknown}
@module("#/logger") @scope("logger") external error: (string, logData) => unit = "error"
@val external isDev: bool = "__DEV__"
type window
@val external window: window = "window"
@set external setClearNuxDialog: (window, Nullable.t<string> => unit) => unit = "clearNuxDialog"

type session = {currentAccount: Nullable.t<BadgeUi.account>}
@module("#/state/session") external useSession: unit => session = "useSession"
