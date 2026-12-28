module Types = GroupedNotificationTypes

type reason = [#focus | #significantReturn | #pushOpened]
type options = {isScrolledDown?: bool}
type checkLatest = (Types.feed, reason, option<options>) => unit

type input = {
  activeFeed: React.ref<Types.feed>,
  checkLatest: checkLatest,
  peekLatest: Types.feed => unit,
  scrolledDownFeeds: React.ref<Set.t<Types.feed>>,
}

// Preserve the two-argument call for the optional TS-facing scroll override.
@send external withoutOptions: (checkLatest, option<unit>, Types.feed, reason) => unit = "call"

@module("#/state/events")
external listenPushNotificationOpened: (unit => unit) => unit => unit =
  "listenPushNotificationOpened"

let webNearTopScrollY = 200.0

let useReturnToScreen = ({activeFeed, checkLatest, peekLatest, scrolledDownFeeds}: input) => {
  let isFocused = ReactNavigation.useIsFocused()
  let onReturn = React.useEffectEvent(reason =>
    withoutOptions(checkLatest, None, activeFeed.current, reason)
  )
  let onFocusReturn = React.useEffectEvent(() => {
    if !AppEnv.isWeb {
      withoutOptions(checkLatest, None, activeFeed.current, #focus)
    } else {
      // Native navigation's web restoration runs on the first frame; read
      // the restored offset on the following one, before deciding refresh vs peek.
      NativeView.requestAnimationFrame(() =>
        NativeView.requestAnimationFrame(
          () => {
            let feed = activeFeed.current
            let isScrolledDown = BrowserNavigation.scrollY > webNearTopScrollY
            if isScrolledDown {
              scrolledDownFeeds.current->Set.add(feed)->ignore
            } else {
              scrolledDownFeeds.current->Set.delete(feed)->ignore
            }
            checkLatest(feed, #focus, Some({isScrolledDown: isScrolledDown}))
          },
        )->ignore
      )->ignore
    }
  })
  let wasFocused = React.useRef(false)
  React.useEffect1(() => {
    if isFocused && !wasFocused.current {
      onFocusReturn()
    }
    wasFocused.current = isFocused
    None
  }, [isFocused])
  let onLeftApp = React.useEffectEvent(reason => {
    if isFocused {
      onReturn(reason)
    }
  })
  let onAppReturn = React.useEffectEvent((appReturn: AppState.anyAppReturn) => {
    if AppEnv.isWeb {
      if isFocused {
        peekLatest(activeFeed.current)
      }
    } else if appReturn.isSignificant {
      onLeftApp(#significantReturn)
    } else if isFocused {
      peekLatest(activeFeed.current)
    }
  })
  React.useEffect0(() => {
    let returns = AppState.onAnyAppReturn(appReturn => onAppReturn(appReturn))
    let unlistenPush = listenPushNotificationOpened(() => onLeftApp(#pushOpened))
    Some(
      () => {
        returns.remove()
        unlistenPush()
      },
    )
  })
}
