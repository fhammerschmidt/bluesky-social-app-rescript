module Style = NativeStyle
module Events = NativeEvents
module Navigation = ReactNavigation

type action = LinkBehavior.action
type tabState = | @as(0) InsideAtRoot | @as(1) Inside | @as(2) Outside

@module("#/lib/routes/helpers")
external tabState: (option<Navigation.state>, string) => tabState = "getTabState"

@module("#/state/events") external emitSoftReset: unit => unit = "emitSoftReset"

let exemptPaths = ["/robots.txt", "/security.txt", "/.well-known/"]

// The legacy component intentionally preserves its current tab and native
// accessibility behavior, rather than routing through the modern Link hook.
let onPressInner = (~navigation, ~href, ~action, ~openLink, ~joinIntent, ~event) => {
  let isWeb = AppEnv.isWeb
  let button = isWeb ? BrowserNavigation.clickButtonOptional(event->Option.getUnsafe) : None
  let isLeftClick = isWeb && (Option.isNone(button) || button === Some(0))
  let isMiddleClick = isWeb && button === Some(1)
  let newTab =
    isMiddleClick || (isWeb && LinkBehavior.isClickEventWithMetaKey(event->Option.getUnsafe))
  let shouldHandle = switch event {
  | None => true
  | Some(event) if !isWeb => !Events.defaultPrevented(event)
  | Some(event) =>
    let targetsAllowed = switch BrowserNavigation.clickCurrentTarget(event) {
    | Nullable.Value(element) =>
      switch BrowserNavigation.clickAnchorTarget(element) {
      | None | Some("") | Some("self") => true
      | _ => false
      }
    | _ => true
    }
    if !Events.defaultPrevented(event) && (isLeftClick || isMiddleClick) && targetsAllowed {
      Events.preventGestureDefault(event)
      true
    } else {
      false
    }
  }
  if shouldHandle {
    let href = UrlHelpers.convertBskyAppUrlIfNeeded(href)
    switch UrlHelpers.getChatInviteCodeFromUrl(href) {
    | Some(code) if code !== "" => joinIntent(code, Some(href))
    | _ =>
      if (
        newTab ||
        String.startsWith(href, "http") ||
        String.startsWith(href, "mailto") ||
        Array.some(exemptPaths, path => String.startsWith(href, path))
      ) {
        UseOpenLink.openOne(openLink, href)
      } else {
        let (screen, params) = LinkBehavior.matchPath(href)
        switch action->Option.getOr(#push) {
        | #push => Navigation.dispatch(navigation, Navigation.stackPush(screen, params))
        | #replace => Navigation.dispatch(navigation, Navigation.stackReplace(screen, params))
        | #navigate =>
          switch tabState(Navigation.getStateOptional(navigation), screen) {
          | InsideAtRoot => emitSoftReset()
          | _ => Navigation.navigateWithPop(navigation, screen, params, {"pop": true})
          }
        }
      }
    }
  }
  ()
}

let isModifiedEvent = event => {
  let target = BrowserNavigation.clickCurrentTarget(event)->Nullable.toOption->Option.getUnsafe
  let target = BrowserNavigation.targetAttribute(target, "target")
  target->Option.mapOr(false, value => value !== "" && value !== "_self") ||
  BrowserNavigation.clickMetaKey(event) ||
  BrowserNavigation.clickCtrlKey(event) ||
  BrowserNavigation.clickShiftKey(event) ||
  BrowserNavigation.clickAltKey(event) ||
  BrowserNavigation.clickNativeEvent(event)->Option.mapOr(false, value => value.which === Some(2))
}

@val @scope("Object")
external noUnderline: (
  @as(json`{}`) _,
  option<NativeView.dataSet>,
  {noUnderline: int},
) => NativeView.dataSet = "assign"

let dataSetFor = (dataSet, anchorNoUnderline) =>
  if anchorNoUnderline->Option.getOr(false) {
    Some(noUnderline(dataSet, {noUnderline: 1}))
  } else {
    dataSet
  }

type props = {
  testID?: string,
  style?: Style.t,
  href?: string,
  title?: string,
  children?: React.element,
  hoverStyle?: Style.t,
  noFeedback?: bool,
  asAnchor?: bool,
  dataSet?: NativeView.dataSet,
  anchorNoUnderline?: bool,
  navigationAction?: action,
  onPointerEnter?: unit => unit,
  onPointerLeave?: unit => unit,
  onBeforePress?: unit => unit,
  accessible?: bool,
  accessibilityActions?: array<Events.accessibilityActionInfo>,
  onAccessibilityAction?: Events.accessibilityActionEvent => unit,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  disabled?: bool,
  onPress?: Events.gestureResponderEvent => unit,
  onLongPress?: Events.gestureResponderEvent => unit,
  ref?: ReactRef.t<NativeView.node>,
}

@val @scope("Object")
external hoverProps: (
  NativePressable.LegacyLink.defaults,
  dict<unknown>,
  {children: React.element},
) => PressableWithHover.props = "assign"

module LegacyView = {
  @react.componentWithProps
  let make = (props: props) => {
    let {
      ?testID,
      ?style,
      ?href,
      ?title,
      ?children,
      ?noFeedback,
      ?asAnchor,
      ?accessible,
      ?anchorNoUnderline,
      ?navigationAction,
      ?onBeforePress,
      ?accessibilityActions,
      ?onAccessibilityAction,
      ?dataSet,
    } = props
    let rest = JsObject.omitBabelRest(
      props,
      [
        "testID",
        "style",
        "href",
        "title",
        "children",
        "noFeedback",
        "asAnchor",
        "accessible",
        "anchorNoUnderline",
        "navigationAction",
        "onBeforePress",
        "accessibilityActions",
        "onAccessibilityAction",
        "dataSet",
      ],
    )
    let theme = RescriptUi.useTheme()
    let navigation = LinkBehavior.useNavigationDeduped()
    let anchorHref = asAnchor->Option.getOr(false) ? Some(SanitizeUrl.sanitizeOptional(href)) : None
    let openLink = UseOpenLink.useOpenLink(None)
    let joinIntent = UseIntentHandler.useGroupChatJoinIntent()
    let onPress = React.useCallback6(event => {
      onBeforePress->Option.forEach(callback => callback())
      switch href {
      | Some(href) =>
        onPressInner(
          ~navigation,
          ~href=SanitizeUrl.sanitizeUrl(href),
          ~action=navigationAction,
          ~openLink,
          ~joinIntent,
          ~event,
        )
      | None => ()
      }
    }, (navigation, navigationAction, href, openLink, onBeforePress, joinIntent))
    let actions = Array.concat(
      accessibilityActions->Option.getOr([]),
      [{Events.name: "activate", label: ?title}],
    )
    let dataSet = dataSetFor(dataSet, anchorNoUnderline)
    let children = switch children {
    | Some(children) if JsValue.isTruthy(children) => children
    | _ =>
      <Text>{React.string(title->Option.filter(value => value !== "")->Option.getOr("link"))}</Text>
    }
    if noFeedback->Option.getOr(false) {
      let handle = (event: Events.accessibilityActionEvent) =>
        if event.nativeEvent["actionName"] === "activate" {
          onPress(None)
        } else {
          onAccessibilityAction->Option.forEach(callback => callback(event))
        }
      let children = <NativeView.Linked style href=anchorHref>{children}</NativeView.Linked>
      <WebAuxClickWrapper>
        {React.jsx(
          NativePressable.LegacyLink.make,
          NativePressable.LegacyLink.rippleProps(
            {
              testID,
              onPress,
              accessible,
              accessibilityRole: #link,
              accessibilityActions: actions,
              onAccessibilityAction: handle,
              dataSet,
            },
            rest,
            {android_ripple: {color: RescriptUi.backgroundColor(theme.atoms.bg_contrast_25)}},
            {children: children},
          ),
        )}
      </WebAuxClickWrapper>
    } else {
      let defaults: NativePressable.LegacyLink.defaults = {
        testID,
        ?style,
        onPress,
        accessible,
        accessibilityRole: #link,
        accessibilityLabel: ?(props.accessibilityLabel->Option.orElse(title)),
        accessibilityHint: ?props.accessibilityHint,
        href: ?anchorHref,
        dataSet,
      }
      if props.hoverStyle->Option.mapOr(false, JsValue.isTruthy) {
        React.jsx(PressableWithHover.make, hoverProps(defaults, rest, {children: children}))
      } else {
        React.jsx(
          NativePressable.LegacyLink.make,
          NativePressable.LegacyLink.renderProps(defaults, rest, {children: children}),
        )
      }
    }
  }
}

let make = React.memo(LegacyView.make)
let \"Link" = make

type inlineProps = {
  testID?: string,
  @as("type") kind?: LegacyThemeTypes.typographyVariant,
  style?: Style.t,
  href: string,
  text: React.element,
  numberOfLines?: float,
  lineHeight?: float,
  dataSet?: NativeView.dataSet,
  title?: string,
  onPress?: unit => unit,
  onBeforePress?: unit => unit,
  disableMismatchWarning?: bool,
  navigationAction?: action,
  anchorNoUnderline?: bool,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  onPointerEnter?: unit => unit,
}

type attrs = {target?: string}

type textOverrides = {
  testID: option<string>,
  @as("type") kind: LegacyThemeTypes.typographyVariant,
  style: option<Style.t>,
  numberOfLines: option<float>,
  lineHeight: option<float>,
  dataSet: option<NativeView.dataSet>,
  title: option<string>,
  hrefAttrs: attrs,
  onPress: option<Events.gestureResponderEvent> => unit,
  accessibilityRole: [#link],
  href: string,
}

@val @scope("Object")
external textProps: (textOverrides, dict<unknown>, {children: React.element}) => Text.props =
  "assign"

let labelText = text => typeof(text) === #string ? JsValue.toString(text) : ""

module InlineView = {
  @react.componentWithProps
  let make = (props: inlineProps) => {
    let {
      ?testID,
      ?kind,
      ?style,
      href,
      text,
      ?numberOfLines,
      ?lineHeight,
      ?dataSet,
      ?title,
      ?onPress,
      ?onBeforePress,
      ?disableMismatchWarning,
      ?navigationAction,
      ?anchorNoUnderline,
    } = props
    let kind = kind->Option.getOr(#md)
    let rest = JsObject.omitBabelRest(
      props,
      [
        "testID",
        "type",
        "style",
        "href",
        "text",
        "numberOfLines",
        "lineHeight",
        "dataSet",
        "title",
        "onPress",
        "onBeforePress",
        "disableMismatchWarning",
        "navigationAction",
        "anchorNoUnderline",
      ],
    )
    let navigation = LinkBehavior.useNavigationDeduped()
    let {linkWarningDialogControl} = GlobalDialogControls.useGlobalDialogsControlContext()
    let openLink = UseOpenLink.useOpenLink(None)
    let joinIntent = UseIntentHandler.useGroupChatJoinIntent()
    let disableMismatchWarningFlag = disableMismatchWarning->Option.getOr(false)
    if !disableMismatchWarningFlag && typeof(text) !== #string {
      Console.error("Unable to detect mismatching label")
    }
    let dataSet = dataSetFor(dataSet, anchorNoUnderline)
    let press = ReactState.useCallback10(event => {
      let displayText = labelText(text)
      if !disableMismatchWarningFlag && UrlHelpers.linkRequiresWarning(href, displayText) {
        event->Option.forEach(Events.preventGestureDefaultIfPresent)
        linkWarningDialogControl.open_({href, displayText})
      }
      let modified = AppEnv.isWeb && href !== "#" && event->Option.mapOr(false, isModifiedEvent)
      if !modified {
        onBeforePress->Option.forEach(callback => callback())
        switch onPress {
        | Some(callback) =>
          event->Option.forEach(Events.preventGestureDefaultIfPresent)
          callback()
        | None =>
          onPressInner(
            ~navigation,
            ~href=SanitizeUrl.sanitizeUrl(href),
            ~action=navigationAction,
            ~openLink,
            ~joinIntent,
            ~event,
          )
        }
      }
    }, (
      onBeforePress,
      onPress,
      navigation,
      href,
      text,
      disableMismatchWarning,
      navigationAction,
      openLink,
      linkWarningDialogControl,
      joinIntent,
    ))
    let hrefAttrs = React.useMemo1(
      () => UrlHelpers.isExternalUrl(href) ? {target: "_blank"} : {},
      [href],
    )
    React.jsx(
      Text.make,
      textProps(
        {
          testID,
          kind,
          style,
          numberOfLines,
          lineHeight,
          dataSet,
          title,
          hrefAttrs,
          onPress: press,
          accessibilityRole: #link,
          href: UrlHelpers.convertBskyAppUrlIfNeeded(SanitizeUrl.sanitizeUrl(href)),
        },
        rest,
        {children: text},
      ),
    )
  }
}

module Inline = {
  let make = React.memo(InlineView.make)
}

let \"TextLink" = Inline.make

type webOverrides = {
  testID: option<string>,
  @as("type") kind: LegacyThemeTypes.typographyVariant,
  style: option<Style.t>,
  href: string,
  text: React.element,
  numberOfLines: option<float>,
  lineHeight: option<float>,
  title: option<string>,
  navigationAction: option<action>,
  disableMismatchWarning: option<bool>,
  onBeforePress: option<unit => unit>,
}

@val @scope("Object")
external webProps: (webOverrides, dict<unknown>) => inlineProps = "assign"

type staticOverrides = {
  testID: option<string>,
  @as("type") kind: LegacyThemeTypes.typographyVariant,
  style: option<Style.t>,
  numberOfLines: option<float>,
  lineHeight: option<float>,
  title: option<string>,
}

@val @scope("Object")
external staticProps: (staticOverrides, dict<unknown>, {children: React.element}) => Text.props =
  "assign"

module WebOnlyView = {
  @react.componentWithProps
  let make = (props: inlineProps) => {
    let {
      ?testID,
      ?kind,
      ?style,
      href,
      text,
      ?numberOfLines,
      ?lineHeight,
      ?navigationAction,
      ?disableMismatchWarning,
      ?onBeforePress,
    } = props
    let kind = kind->Option.getOr(#md)
    let rest = JsObject.omitBabelRest(
      props,
      [
        "testID",
        "type",
        "style",
        "href",
        "text",
        "numberOfLines",
        "lineHeight",
        "navigationAction",
        "disableMismatchWarning",
        "onBeforePress",
      ],
    )
    if AppEnv.isWeb {
      React.jsx(
        Inline.make,
        webProps(
          {
            testID,
            kind,
            style,
            href,
            text,
            numberOfLines,
            lineHeight,
            title: props.title,
            navigationAction,
            disableMismatchWarning,
            onBeforePress,
          },
          rest,
        ),
      )
    } else {
      React.jsx(
        Text.make,
        staticProps(
          {testID, kind, style, numberOfLines, lineHeight, title: props.title},
          rest,
          {children: text},
        ),
      )
    }
  }
}

module WebOnly = {
  let make = React.memo(WebOnlyView.make)
}

let \"TextLinkOnWebOnly" = WebOnly.make
