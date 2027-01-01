type props = {
  profile: ProfileModeration.view,
  moderationOpts: ProfileModeration.options,
  disableHint?: bool,
}

@react.componentWithProps
let make = ({profile, moderationOpts, ?disableHint}: props) => {
  let {translate: l} = Lingui.useLingui()
  let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
  let subscribeDialogControl = Dialog.useDialogControl()
  let (
    activitySubscriptionsNudged,
    setActivitySubscriptionsNudged,
  ) = ActivitySubscriptionsNudged.useActivitySubscriptionsNudged()
  let (showTooltip, setShowTooltip) = ReactState.useBoolState(false)
  React.useEffect1(() => {
    if !activitySubscriptionsNudged {
      let timer = Timer.setTimeout(() => setShowTooltip(true), 500.)
      Some(() => Timer.clearTimeout(timer))
    } else {
      None
    }
  }, [activitySubscriptionsNudged])
  let onDismissTooltip = visible => {
    if !visible {
      setShowTooltip(false)
      setActivitySubscriptionsNudged(true)
    }
  }
  let onPress = React.useCallback1(
    (_: NativeEvents.gestureResponderEvent) => DialogTypes.openControl(subscribeDialogControl),
    [subscribeDialogControl],
  )
  let name = CreateSanitizedDisplayName.createSanitizedDisplayName(
    profile,
    Some(true),
    Nullable.undefined,
  )
  let wrappedOnPress = requireEmailVerification(
    onPress,
    ~config={
      instructions: [
        React.jsxKeyed(
          Lingui.transComponent,
          Lingui.msgTag`Before you can get notifications for ${Lingui.Text(
            name,
          )}'s posts, you must first verify your email.`,
          ~key="message",
          (),
        ),
      ],
    },
  )
  let isSubscribed = switch ProfileModeration.viewer(profile)
  ->Nullable.toOption
  ->Option.flatMap(viewer => ProfileModeration.activitySubscription(viewer)->Nullable.toOption) {
  | Some(subscription) => subscription.post || subscription.reply
  | None => false
  }
  let icon = isSubscribed
    ? SvgIconBellRinging.\"BellRinging_Filled_Corner0_Rounded"
    : SvgIconBellPlus.\"BellPlus_Stroke2_Corner0_Rounded"
  let tooltipVisible = showTooltip && !(disableHint->Option.getOr(false))
  <>
    <Tooltip.OuterView visible=tooltipVisible onVisibleChange=onDismissTooltip position=#bottom>
      <Tooltip.TargetView>
        <Button
          accessibilityRole="button"
          testID="dmBtn"
          size=#small
          color={tooltipVisible ? #primary_subtle : #secondary}
          shape=#round
          label={l(Lingui.msgTag`Get notified when ${Lingui.Text(name)} posts`)}
          onPress=wrappedOnPress
        >
          <Button.Icon icon size=#md />
        </Button>
      </Tooltip.TargetView>
      <Tooltip.BubbleTextView label={l(Lingui.msgTag`Get notified about new posts`)}>
        {Lingui.trans(Lingui.msgTag`Get notified about new posts`)}
      </Tooltip.BubbleTextView>
    </Tooltip.OuterView>
    <SubscribeProfileDialog control=subscribeDialogControl profile moderationOpts />
  </>
}

let \"SubscribeProfileButton" = make
