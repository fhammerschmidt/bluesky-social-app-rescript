module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration

type labelerPref = {did: string}
type moderationPrefs = {labelers: array<labelerPref>, adultContentEnabled: bool}
type preferences = {moderationPrefs: moderationPrefs}

type preferenceQuery = {
  isLoading: bool,
  error: Nullable.t<Bindings.JsPromise.reason>,
  data: Nullable.t<preferences>,
}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferenceQuery = "usePreferencesQuery"

type labelersQuery = {
  isLoading: bool,
  data: Nullable.t<array<Profile.labeler>>,
  error: Nullable.t<Bindings.JsPromise.reason>,
}

@module("#/state/queries/preferences")
external useMyLabelersQuery: unit => labelersQuery = "useMyLabelersQuery"

type removeInput = {dids: array<string>}
type removeMutation = {mutateAsync: removeInput => promise<unit>, isPending: bool}

@module("#/state/queries/labeler")
external useRemoveLabelersMutation: unit => removeMutation = "useRemoveLabelersMutation"

type adultPref = {enabled: bool}
type adultMutation = {mutateAsync: adultPref => promise<unit>, variables: Nullable.t<adultPref>}

@module("#/state/queries/preferences")
external usePreferencesSetAdultContentMutation: unit => adultMutation =
  "usePreferencesSetAdultContentMutation"

type unreadCounts = {total: float}
type unreadData = {unreadCounts: unreadCounts}
type unreadQuery = {data: Nullable.t<unreadData>}

@module("#/state/queries/moderation-inbox")
external useModerationInboxUnreadCountQuery: unit => unreadQuery =
  "useModerationInboxUnreadCountQuery"

type dialogs = {mutedWordsDialogControl: BadgeUi.dialogControl}

@module("#/components/dialogs/Context")
external useGlobalDialogsControlContext: unit => dialogs = "useGlobalDialogsControlContext"

type flags = {adultContentDisabled: bool, isDeclaredUnderAdultAge: bool}
type ageState = {access: string}
type access = {"Full": string}
type ageAssurance = {flags: flags, state: ageState, @as("Access") access: access}
@module("#/ageAssurance") external useAgeAssurance: unit => ageAssurance = "useAgeAssurance"

@module("#/state/birthdate")
external useIsBirthdateUpdateAllowed: unit => bool = "useIsBirthdateUpdateAllowed"

type aaCopy = {notice: string}

@module("#/components/ageAssurance/useAgeAssuranceCopy")
external useAgeAssuranceCopy: unit => aaCopy = "useAgeAssuranceCopy"

@module("#/state/session/additional-moderation-authorities")
external isNonConfigurableModerationAuthority: string => bool =
  "isNonConfigurableModerationAuthority"

@module("#/env") external isIos: bool = "IS_IOS"
@module("@bsky/sdk/moderation") external labels: dict<UseLabelInfo.definition> = "LABELS"
@get_index external labelAt: (dict<UseLabelInfo.definition>, string) => UseLabelInfo.definition = ""
@send external errorToString: Bindings.JsPromise.reason => string = "toString"
type safeError = {safeMessage: unknown}
type messageError = {message: unknown}
@module("#/logger") @scope("logger") external logSafeError: (string, safeError) => unit = "error"

@module("#/logger") @scope("logger")
external logMessageError: (string, messageError) => unit = "error"

@module("#/alf") @scope(("atoms", "rounded_sm")) external roundedSmRadius: float = "borderRadius"

module Tip = {
  type props = {@as("type") kind: [#tip], style: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module AccountLink = {
  type props = {to: string, label: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module ExternalLink = {
  type props = {
    to: string,
    label: string,
    onPress: RescriptUi.gestureEvent => bool,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module RenderLink = {
  type props = {
    label: string,
    testID: string,
    to: string,
    style?: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module RenderButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module AgeAdmonition = {
  type props = {style: Style.t, children: React.element}

  @module("#/components/ageAssurance/AgeAssuranceAdmonition")
  external make: React.component<props> = "AgeAssuranceAdmonition"
}

module Switch = {
  type props = {}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Switch"
}

module CleanupButton = {
  type props = {
    color: [#primary_subtle],
    label: string,
    onPress: unit => promise<unit>,
    disabled: bool,
    children: React.element,
  }

  @module("#/components/Admonition") external make: React.component<props> = "Button"
}
