module Style = NativeStyle

type mutation<'a> = {mutateAsync: 'a => promise<unknown>, isPending: bool}

// Native TanStack results track property reads; keep selected reads eager.
@get external mutationAsync: mutation<'a> => 'a => promise<unknown> = "mutateAsync"
@get external mutationPending: mutation<'a> => bool = "isPending"
type newSavedFeed = RescriptAtproto.SavedFeed.input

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
@module("#/lib/haptics/Haptics") external useHaptics: unit => haptics = "useHaptics"

@module("#/components/Toast") external showToast: string => unit = "show"
type errorToast = {@as("type") kind: [#error]}
@module("#/components/Toast") external showErrorToast: (string, errorToast) => unit = "show"
type logError = {message: unknown}
@module("#/logger") @scope("logger") external logError: (string, logError) => unit = "error"

let listModerationAction = (action, success, failure) =>
  NativeControl.createSelectedAwaitGuard(() => Some({
    start: () => action(),
    onSuccess: () => success(),
    onFailure: reason => failure(JsValue.toUnknown(reason)),
  }))()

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

let togglePinnedList = (
  {
    confirm,
    pinnedMessage,
    config,
    uri,
    updateSavedFeeds,
    addSavedFeeds,
    showPinned,
    onSaved,
    onError,
  }: toggleArgs,
) =>
  NativeControl.createSelectedAwaitGuard(() => {
    confirm()
    let message = pinnedMessage()
    Some({
      start: () =>
        switch config {
        | Some(config) =>
          let pinned = !RescriptAtproto.SavedFeed.pinned(config)
          updateSavedFeeds([RescriptAtproto.SavedFeed.withPinned(config, pinned)])
        | None => addSavedFeeds([{kind: #list, value: uri, pinned: true}])
        },
      onSuccess: () =>
        switch config {
        | Some(_) => showPinned(message)
        | None => onSaved()
        },
      onFailure: reason => onError(JsValue.toUnknown(reason)),
    })
  })()

// The app's route and RichText APIs project the original SDK objects without
// rebuilding or stripping fields.
@get
external creatorProfile: RescriptAtproto.Graph.listView => AvatarPreviewUi.profileLink = "creator"

@get
external descriptionFacets: RescriptAtproto.Graph.listView => option<
  array<Bindings.SdkRichText.facet>,
> = "descriptionFacets"

@module("#/lib/routes/links") external makeListLink: (string, string) => string = "makeListLink"

module RichText = {
  type props = {value: Bindings.SdkRichText.t, style: Style.t}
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

@module("#/state/queries/preferences")
external useRemoveFeedMutation: unit => mutation<RescriptAtproto.SavedFeed.t> =
  "useRemoveFeedMutation"

type optOutAction = [#optOut | #undo]
type safeLog = {safeMessage: unknown}
@module("#/logger") @scope("logger") external logSafeError: (string, safeLog) => unit = "error"
