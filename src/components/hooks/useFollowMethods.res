type props = {
  profile: ProfileModeration.view,
  logContext: ProfileMutations.followLogContext,
  onFollow?: unit => unit,
}

type methods = {follow: unit => unit, unfollow: unit => unit}
type logDetails = {message: string}

let useFollowMethods = ({profile, logContext, ?onFollow}: props) => {
  let {translate} = Lingui.useLingui()
  let requireAuth = SessionContexts.useRequireAuth()
  let (queueFollow, queueUnfollow) = ProfileMutations.useProfileFollowMutationQueue(
    profile,
    logContext,
    None,
    None,
  )
  let report = (message, reason) => {
    Logger.logger.error(
      LoggerTypes.Text(message),
      Some(({message: JsValue.toString(reason)}: logDetails)),
    )
    let raw = JsValue.toUnknown(reason)
    let aborted =
      raw !== JsValue.toUnknown(Nullable.null) &&
      raw !== JsValue.toUnknown(Nullable.undefined) &&
      JsObject.get(raw, "name") === JsValue.toUnknown("AbortError")
    if !aborted {
      Toast.showText(translate(Lingui.msgTag`An issue occurred, please try again.`), {kind: #error})
    }
  }
  let follow = React.useCallback4(() => {
    let handle = NativeControl.createAwaitGuard(
      queueFollow,
      () => onFollow->Option.forEach(callback => callback()),
      reason => report("useFollowMethods: failed to follow", reason),
    )
    requireAuth(() => JsValue.toUnknown(handle()))
  }, (translate, queueFollow, requireAuth, onFollow))
  let unfollow = React.useCallback3(() => {
    let handle = NativeControl.createAwaitGuard(
      queueUnfollow,
      () => (),
      reason => report("useFollowMethods: failed to unfollow", reason),
    )
    requireAuth(() => JsValue.toUnknown(handle()))
  }, (translate, queueUnfollow, requireAuth))
  {follow, unfollow}
}
