module Profile = Bindings.ProfileModeration

type likeProps = {uri: string, cid: string}
type unlikeProps = {uri: string}
type likeResult = {uri: string}
type likeMutation = {mutateAsync: likeProps => promise<likeResult>, isPending: bool}
type unlikeMutation = {mutateAsync: unlikeProps => promise<unit>, isPending: bool}
@module("#/state/queries/like") external useLikeMutation: unit => likeMutation = "useLikeMutation"

@module("#/state/queries/like")
external useUnlikeMutation: unit => unlikeMutation = "useUnlikeMutation"

type toggleLiked = (
  PostUi.analytics,
  Profile.labeler,
  ProfileHeaderActionsUi.haptics,
  string,
  unlikeProps => promise<unit>,
  likeProps => promise<likeResult>,
  (float => float) => unit,
  string => unit,
  Bindings.Lingui.descriptor => string,
) => promise<unit>

module LikedByLink = {
  type params = {name: string}
  type destination = {screen: [#ProfileLabelerLikedBy], params: params}

  type props = {
    to: destination,
    size: [#tiny],
    label: string,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type labelerPreference = {did: string}
type moderationPrefs = {labelers: array<labelerPreference>}
type preferenceData = {moderationPrefs: moderationPrefs}
type preferenceQuery = {data: Nullable.t<preferenceData>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferenceQuery = "usePreferencesQuery"

type subscribeProps = {did: string, subscribe: bool}
type subscriptionVariables = {subscribe: Nullable.t<bool>}

type subscriptionMutation = {
  mutateAsync: subscribeProps => promise<unit>,
  variables: Nullable.t<subscriptionVariables>,
  reset: unit => unit,
}

@module("#/state/queries/labeler")
external useLabelerSubscriptionMutation: unit => subscriptionMutation =
  "useLabelerSubscriptionMutation"

type toggleSubscription = (
  Profile.view,
  bool,
  ProfileHeaderActionsUi.haptics,
  subscribeProps => promise<unit>,
  PostUi.analytics,
  unit => unit,
  BadgeUi.dialogControl,
) => promise<unit>

module SubscriptionButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
