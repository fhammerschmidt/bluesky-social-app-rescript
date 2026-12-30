module Toast = RescriptUi.Toast

let toggleLabelerLiked: ProfileHeaderLabelerUi.toggleLiked = (
  ax,
  labeler,
  haptics,
  likeUri,
  unlikeMod,
  likeMod,
  setLikeCount,
  setLikeUri,
  translate,
) => {
  let onFailure = e => {
    Toast.showText(
      translate(
        Lingui.msgTag`There was an issue contacting the server, please check your internet connection and try again.`,
      ),
      {kind: #error},
    )
    PostUi.loggerErrorRaw(
      PostUi.logger(ax),
      "Failed to toggle labeler like",
      dict{"message": JsPromise.rawMessage(e)},
    )->ignore
  }
  if !JsValue.isTruthy(labeler) {
    Promise.resolve()
  } else if JsValue.isTruthy(likeUri) {
    NativeControl.createAwaitGuard(
      _ => {
        haptics.tap()
        unlikeMod({uri: likeUri})
      },
      () => {
        setLikeCount(count => count - 1.)
        setLikeUri("")
      },
      onFailure,
    )()
  } else {
    NativeControl.createAwaitBranchGuard((_, _) => NativeControl.Handled({
      run: () => {
        haptics.tap()
        likeMod({
          uri: ProfileModeration.labelerUri(labeler),
          cid: ProfileModeration.labelerCid(labeler),
        })
      },
      onSuccess: result => {
        setLikeCount(count => count + 1.)
        setLikeUri(result.uri)
      },
      onFailure,
    }))((), ())
  }
}

let toggleLabelerSubscription: ProfileHeaderLabelerUi.toggleSubscription = (
  profile,
  isSubscribed,
  haptics,
  toggleSubscription,
  ax,
  reset,
  cantSubscribePrompt,
) => {
  let subscribe = !isSubscribed
  let subscribeMetric = subscribe
    ? MetricEvent.moderationSubscribedToLabeler
    : MetricEvent.moderationUnsubscribedFromLabeler
  NativeControl.createPreparedAwaitRecovery(
    _ => haptics.confirm(),
    _ => None,
    (_, _) => (),
    _ => toggleSubscription({did: ProfileModeration.did(profile), subscribe}),
    (_, _) => PostUi.metricEvent(ax, subscribeMetric, {}),
    (_, e) => {
      reset()
      let message = JsPromise.errorMessageProperty(e)
      if message === "MAX_LABELERS" {
        BadgeUi.openDialog(cantSubscribePrompt)
      } else {
        PostUi.loggerErrorRaw(
          PostUi.logger(ax),
          "Failed to subscribe to labeler",
          dict{"message": JsPromise.rawMessage(e)},
        )->ignore
      }
    },
  )()
}

module Buttons = {
  @react.componentWithProps
  let make = (props: ProfileHeaderLabelerButtons.props) =>
    ProfileHeaderLabelerButtons.useLabelerButtonsCore(props, toggleLabelerSubscription)
}

@react.componentWithProps
let make = (props: ProfileHeaderLabelerCore.props) =>
  ProfileHeaderLabelerCore.useProfileLabelerCore(props, Buttons.make, toggleLabelerLiked)

let make = React.memo(make)
let \"ProfileHeaderLabeler" = make
let \"HeaderLabelerButtons" = Buttons.make
