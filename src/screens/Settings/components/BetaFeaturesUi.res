module Style = Bindings.NativeStyle
type feature = {key: string, name: string, description?: string}
type accountStorage
@module("#/storage") external accountStorage: accountStorage = "account"
@send external setBetaUser: (accountStorage, (string, string), bool) => unit = "set"
@get external handle: BadgeUi.account => string = "handle"
type sentryClient
type sentryOptions = {enabled: Nullable.t<bool>}

@module("#/logger/sentry/lib") @scope("Sentry") @return(nullable)
external getSentryClient: unit => option<sentryClient> = "getClient"

@send external sentryOptions: sentryClient => sentryOptions = "getOptions"
type feedback = {name: option<string>, message: string}
type tags = {betaFeature: string}
type keys = {keys: array<string>}
type contexts = {betaFeatures: keys}
type context = {tags: tags, contexts: contexts}
type feedbackOptions = {captureContext: context}

@module("#/logger/sentry/lib") @scope("Sentry")
external captureFeedback: (feedback, feedbackOptions) => unknown = "captureFeedback"

type logError = {safeMessage: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logError) => unit = "error"
type errorToast = {@as("type") kind: [#error]}
@module("#/components/Toast") external showError: (string, errorToast) => unit = "show"

@module("#/analytics/features")
external getTargetedFeatures: Bindings.Lingui.i18n => array<feature> = "getTargetedFeatures"

type betaMutation = {mutateAsync: bool => promise<unit>}

@module("#/state/queries/preferences")
external useSetIsBetaUserMutation: unit => betaMutation = "useSetIsBetaUserMutation"

@module("#/env") external isWeb: bool = "IS_WEB"

module Button = {
  type props = {
    disabled?: bool,
    label: string,
    size: [#small | #large],
    color: [#primary | #primary_subtle | #secondary],
    onPress: unit => unit,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DialogInput = {
  type props = {
    multiline: bool,
    autoFocus: bool,
    numberOfLines: float,
    label: string,
    style: Style.t,
    value: string,
    maxLength: int,
    onChangeText: string => unit,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Input"
}

module CharProgress = {
  type props = {count: int, max: int}

  @module("#/view/com/composer/char-progress/CharProgress")
  external make: React.component<props> = "CharProgress"
}

@module("#/analytics") @scope("features")
external refresh: GrowthbookUi.refreshOptions => promise<unit> = "refresh"
