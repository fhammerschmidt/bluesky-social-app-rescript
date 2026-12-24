module Style = Bindings.NativeStyle

type mutation<'a> = {mutateAsync: 'a => promise<unknown>, isPending: bool}
type muteArgs = {uri: string, mute: bool}
type blockArgs = {uri: string, block: bool}
type newSavedFeed = {@as("type") kind: [#list], value: string, pinned: bool}

@module("#/state/queries/list")
external useListMuteMutation: unit => mutation<muteArgs> = "useListMuteMutation"

@module("#/state/queries/list")
external useListBlockMutation: unit => mutation<blockArgs> = "useListBlockMutation"

@module("#/state/queries/preferences")
external useAddSavedFeedsMutation: unit => mutation<array<newSavedFeed>> =
  "useAddSavedFeedsMutation"

@module("#/state/queries/preferences")
external useUpdateSavedFeedsMutation: unit => mutation<array<RescriptAtproto.SavedFeed.t>> =
  "useUpdateSavedFeedsMutation"

@get @return(nullable)
external savedFeeds: ProfileListScreenUi.preferences => option<array<RescriptAtproto.SavedFeed.t>> =
  "savedFeeds"

type haptics = {confirm: unit => unit}
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"

type moderationMetric = {listType: [#mute | #block]}

@send
external metric: (
  PostUi.analytics,
  [#"moderation:subscribedToList" | #"moderation:unsubscribedFromList"],
  moderationMetric,
) => unit = "metric"

@module("#/components/Toast") external showToast: string => unit = "show"
type errorToast = {@as("type") kind: [#error]}
@module("#/components/Toast") external showErrorToast: (string, errorToast) => unit = "show"
type logError = {message: unknown}
@module("#/logger") @scope("logger") external logError: (string, logError) => unit = "error"

@module("./listSubscriptionNativeActions")
external listModerationAction: (
  unit => promise<unknown>,
  unit => unit,
  unknown => unit,
) => promise<unit> = "listModerationAction"

type toggleArgs = {
  confirm: unit => unit,
  pinnedMessage: unit => string,
  config: option<RescriptAtproto.SavedFeed.t>,
  uri: string,
  updateSavedFeeds: array<RescriptAtproto.SavedFeed.t> => promise<unknown>,
  addSavedFeeds: array<newSavedFeed> => promise<unknown>,
  showPinned: string => unit,
  onSaved: unit => unit,
  onError: unknown => unit,
}

@module("./listSubscriptionNativeActions")
external togglePinnedList: toggleArgs => promise<unit> = "togglePinnedList"

// The app's route and RichText APIs project the original SDK objects without
// rebuilding or stripping fields.
@get
external creatorProfile: RescriptAtproto.Graph.listView => AvatarPreviewUi.profileLink = "creator"

@get
external descriptionFacets: RescriptAtproto.Graph.listView => option<
  array<Bindings.RichText.facet>,
> = "descriptionFacets"

@module("#/lib/routes/links") external makeListLink: (string, string) => string = "makeListLink"

module RichText = {
  type props = {value: Bindings.RichText.t, style: Style.t}
  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module Button = {
  type props = {
    testID: string,
    color: [#secondary | #primary_subtle],
    label: string,
    onPress: unit => promise<unit>,
    disabled: bool,
    size: [#small],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module MenuRoot = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module MenuOuter = {
  type props = {showCancel: bool, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module MenuItemIcon = {
  type props = {position?: [#left | #right], icon: TEMPLATE.icon}
  @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
}

module Prompt = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    onConfirm: unit => promise<unit>,
    confirmButtonCta: string,
    confirmButtonColor?: [#negative],
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

type deleteArgs = {uri: string}

@module("#/state/queries/list")
external useListDeleteMutation: unit => mutation<deleteArgs> = "useListDeleteMutation"

@module("#/state/queries/preferences")
external useRemoveFeedMutation: unit => mutation<RescriptAtproto.SavedFeed.t> =
  "useRemoveFeedMutation"

type optOutAction = [#optOut | #undo]
type optOutMetric = {starterPack: string, action: optOutAction}

@send
external optOutMetric: (PostUi.analytics, @as("starterPack:optOut") _, optOutMetric) => unit =
  "metric"

type safeLog = {safeMessage: unknown}
@module("#/logger") @scope("logger") external logSafeError: (string, safeLog) => unit = "error"

type optOutOptions = {
  list: RescriptAtproto.Graph.listView,
  onSuccess: optOutAction => unit,
  onError: unknown => unit,
}

type optOutArgs = {referenceListOptOut: Nullable.t<string>}
type optOutResult = {mutate: optOutArgs => unknown, isPending: bool}

@module("#/state/queries/list")
external useReferenceListOptOutMutation: optOutOptions => optOutResult =
  "useReferenceListOptOutMutation"

module CreateOrEditListDialog = {
  type props = {control: BadgeUi.dialogControl, list: RescriptAtproto.Graph.listView}

  @module("#/components/dialogs/lists/CreateOrEditListDialog")
  external make: React.component<props> = "CreateOrEditListDialog"
}

module ReportDialog = {
  type props = {control: BadgeUi.dialogControl, showSuccessToast: bool, subject: dict<unknown>}

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}

module ShareSheet = {
  type subject = {
    @as("type") kind: [#list],
    uri: string,
    authorDid: string,
    url: string,
    title: string,
  }

  type props = {control: BadgeUi.dialogControl, subject: subject}

  @module("#/components/ShareDialog/ShareSheet")
  external make: React.component<props> = "ShareSheet"
}
