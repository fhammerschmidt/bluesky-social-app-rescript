module Events = NativeEvents
module Navigation = ReactNavigation

type params = dict<string>
type route = {screen?: string, params?: params, href?: string}
@unboxed type destination = Path(string) | Route(route)
type action = [#push | #replace | #navigate]

type navigationProps = {
  testID?: string,
  to: destination,
  action?: action,
  onPress?: Events.linkPress,
  onLongPress?: Events.linkPress,
  download?: string,
  shareOnLongPress?: bool,
  shouldProxy?: bool,
  preferNativeApp?: bool,
  peek?: bool,
  onMouseEnter?: unit => unit,
  onMouseLeave?: unit => unit,
}

type baseProps = {...navigationProps, disableMismatchWarning?: bool}
type options = {...baseProps, displayText: string, overridePresentation?: bool}

type routeMatcher

@module("#/routes") @scope("router") @return(nullable)
external matchName: string => option<routeMatcher> = "matchName"

@send external buildHref: (routeMatcher, option<params>) => option<string> = "build"

@module("#/routes") @scope("router")
external matchPath: string => (string, option<params>) = "matchPath"

@module("#/lib/hooks/useNavigationDeduped")
external useNavigationDeduped: unit => Navigation.navigation = "useNavigationDeduped"

type openOptions = {preferNativeApp?: bool}
type openLink = (string, option<bool>, option<bool>) => unit
@module("#/lib/hooks/useOpenLink") external useOpenLink: openOptions => openLink = "useOpenLink"
// The unmodified internal-link fallback sends only a URL, rather than explicit overrides.
@send external openOne: (openLink, @as(json`undefined`) _, string) => unit = "call"
@module("#/lib/constants") external downloadUrl: string = "BSKY_DOWNLOAD_URL"

let resolvePath = path => UrlHelpers.convertBskyAppUrlIfNeeded(SanitizeUrl.sanitizeUrl(path))

let resolveHref = (to: destination) =>
  switch to {
  | Path(path) => Some(resolvePath(path))
  | Route({?screen, ?params, ?href}) =>
    switch screen {
    | Some(screen) if screen !== "" =>
      matchName(screen)->Option.flatMap(route => buildHref(route, params))
    | _ => href->Option.flatMap(path => path === "" ? None : Some(resolvePath(path)))
    }
  }

let isClickEventWithMetaKey = event =>
  AppEnv.isWeb &&
  (BrowserNavigation.clickMetaKey(event) ||
  BrowserNavigation.clickAltKey(event) ||
  BrowserNavigation.clickCtrlKey(event) ||
  BrowserNavigation.clickShiftKey(event))

// A real anchor with default target="" returns the empty string in the legacy helper.
@unboxed type targetCheck = Boolean(bool) | Text(string) | @as(null) Null | @as(undefined) Undefined

let isClickTargetExternal = event =>
  if !AppEnv.isWeb {
    Boolean(false)
  } else {
    switch BrowserNavigation.clickCurrentTarget(event) {
    | Nullable.Null => Null
    | Nullable.Undefined => Undefined
    | Nullable.Value(element) =>
      switch BrowserNavigation.anchorTarget(element) {
      | None => Undefined
      | Some("") => Text("")
      | Some(target) => Boolean(target !== "_self")
      }
    }
  }

let isModifiedClickEvent = event =>
  AppEnv.isWeb &&
  (isClickEventWithMetaKey(event) ||
  JsValue.isTruthy(isClickTargetExternal(event)) ||
  BrowserNavigation.clickButton(event) !== 0)

let shouldClickOpenNewTab = event =>
  AppEnv.isWeb &&
  (isClickEventWithMetaKey(event) ||
  JsValue.isTruthy(isClickTargetExternal(event)) ||
  BrowserNavigation.clickButton(event) === 1)

let stopped = (callback, event) =>
  callback->Option.mapOr(false, press => press(event) === Events.False)

let requiresWarning = (~disabled, ~displayText, ~isExternal, ~href) =>
  !(disabled->Option.getOr(false)) &&
  displayText !== "" &&
  isExternal &&
  UrlHelpers.linkRequiresWarning(href, displayText)

type result = {
  isExternal: bool,
  href: string,
  onPress: Events.gestureResponderEvent => unit,
  onLongPress: Events.gestureResponderEvent => unit,
  openExternally: unit => unit,
}

let useLink = (
  {
    to,
    displayText,
    ?action,
    ?disableMismatchWarning,
    onPress: ?outerOnPress,
    onLongPress: ?outerOnLongPress,
    ?shareOnLongPress,
    ?overridePresentation,
    ?shouldProxy,
    ?preferNativeApp,
  }: options,
): result => {
  let navigation = useNavigationDeduped()
  let href = React.useMemo1(() => resolveHref(to), [to])
  let href = switch href {
  | Some(href) if href !== "" => href
  | _ =>
    JsExn.throw(
      JsError.make(
        "Could not resolve screen. Link `to` prop must be a string or an object with `screen` and `params` properties",
      ),
    )
  }
  let action = action->Option.getOr(#push)
  let isExternal = UrlHelpers.isExternalUrl(href)
  let {linkWarningDialogControl} = GlobalDialogControls.useGlobalDialogsControlContext()
  let openLink = useOpenLink({preferNativeApp: ?preferNativeApp})
  let groupChatJoinIntent = UseIntentHandler.useGroupChatJoinIntent()
  let onPress = ReactState.useCallback12(event => {
    if !stopped(outerOnPress, event) {
      let warning = requiresWarning(
        ~disabled=disableMismatchWarning,
        ~displayText,
        ~isExternal,
        ~href,
      )
      if AppEnv.isWeb {
        Events.preventGestureDefault(event)
      }
      switch UrlHelpers.getChatInviteCodeFromUrl(href) {
      | Some(code) if code !== "" => groupChatJoinIntent(code, Some(href))
      | _ =>
        if warning {
          linkWarningDialogControl.open_({href, displayText})
        } else if isExternal {
          openLink(href, overridePresentation, shouldProxy)
        } else {
          let newTab = shouldClickOpenNewTab(event)
          if UrlHelpers.isBskyDownloadUrl(href) {
            Sharing.shareUrl(downloadUrl)->ignore
          } else if newTab || String.startsWith(href, "http") || String.startsWith(href, "mailto") {
            openOne(openLink, href)
          } else {
            let (screen, params) = matchPath(href)
            let parent = if AppEnv.isNative && screen !== "NotFound" {
              let names =
                navigation->Navigation.getStateOptional->Option.flatMap(Navigation.routeNames)
              if (
                !(names->Option.mapOr(false, names => names->Array.some(name => name === screen)))
              ) {
                navigation
                ->Navigation.getParent
                ->Option.flatMap(parent => {
                  let names = parent->Navigation.getState->Navigation.routeNames->Option.getUnsafe
                  names->Array.includes(`${screen}Tab`) ? Some(parent) : None
                })
              } else {
                None
              }
            } else {
              None
            }
            switch parent {
            | Some(parent) =>
              Navigation.navigateWithParams(
                parent,
                `${screen}Tab`,
                {"screen": screen, "params": params},
              )
            | None =>
              switch action {
              | #push => Navigation.dispatch(navigation, Navigation.stackPush(screen, params))
              | #replace => Navigation.dispatch(navigation, Navigation.stackReplace(screen, params))
              | #navigate => Navigation.navigateWithPop(navigation, screen, params, {"pop": true})
              }
            }
          }
        }
      }
    }
  }, (
    outerOnPress,
    disableMismatchWarning,
    displayText,
    isExternal,
    href,
    openLink,
    action,
    navigation,
    overridePresentation,
    shouldProxy,
    linkWarningDialogControl,
    groupChatJoinIntent,
  ))
  let handleLongPress = React.useCallback5(() =>
    if requiresWarning(~disabled=disableMismatchWarning, ~displayText, ~isExternal, ~href) {
      linkWarningDialogControl.open_({href, displayText, share: true})
    } else {
      Sharing.shareUrl(href)->ignore
    }
  , (disableMismatchWarning, displayText, href, isExternal, linkWarningDialogControl))
  let onLongPress = React.useCallback3(event => {
    if (
      !stopped(outerOnLongPress, event) && AppEnv.isNative && shareOnLongPress->Option.getOr(false)
    ) {
      handleLongPress()
    }
  }, (outerOnLongPress, handleLongPress, shareOnLongPress))
  let openExternally = React.useCallback4(
    () => openLink(href, overridePresentation, shouldProxy),
    (openLink, href, overridePresentation, shouldProxy),
  )
  {isExternal, href, onPress, onLongPress, openExternally}
}

type staticClick = {to: string, onPress: Events.linkPress}

let createStaticClick = (handler: Events.linkPress): staticClick => {
  to: "#",
  onPress: event => {
    Events.preventGestureDefault(event)
    handler(event)->ignore
    Events.False
  },
}

let createStaticClickIfUnmodified = (handler: Events.linkPress) =>
  {
    "onPress": (event: Events.gestureResponderEvent) => {
      if !AppEnv.isWeb || !isModifiedClickEvent(event) {
        Events.preventGestureDefault(event)
        handler(event)->ignore
        Events.False
      } else {
        Events.Void
      }
    },
  }
