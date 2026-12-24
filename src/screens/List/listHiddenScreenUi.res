module Style = Bindings.NativeStyle

@module("#/lib/hooks/useGoBack") external useGoBack: unit => unit => unit = "useGoBack"
@module("#/state/queries/list") external listQueryRoot: string = "RQKEY_ROOT"

@get
external savedFeeds: ProfileListScreenUi.preferences => array<RescriptAtproto.SavedFeed.t> =
  "savedFeeds"

type unsubscribeArgs = {
  setProcessing: bool => unit,
  isMuted: unit => bool,
  isBlocked: unit => bool,
  unmute: unit => promise<unknown>,
  unblock: unit => promise<unknown>,
  unmuteFailure: unknown => unit,
  unblockFailure: unknown => unit,
  success: unit => unit,
}

@module("#/screens/ProfileList/components/listSubscriptionNativeActions")
external unsubscribeHiddenList: unsubscribeArgs => promise<unit> = "unsubscribeHiddenList"

@module("#/screens/ProfileList/components/listSubscriptionNativeActions")
external removeHiddenList: (
  unit => promise<unknown>,
  unit => unit,
  unknown => unit,
  bool => unit,
) => promise<unit> = "removeHiddenList"

module Button = {
  type props<'result> = {
    variant: [#solid],
    color: [#secondary | #primary],
    size: [#large],
    label: string,
    onPress: unit => 'result,
    disabled: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}
