module Style = NativeStyle
module Ui = RescriptUi
module Events = NativeEvents
@unboxed type destination = LinkBehavior.destination = Path(string) | Route(LinkBehavior.route)

let useLink = LinkBehavior.useLink
let useLinkContext = Button.useButtonContext
let createStaticClick = LinkBehavior.createStaticClick
let createStaticClickIfUnmodified = LinkBehavior.createStaticClickIfUnmodified
let isClickEventWithMetaKey = LinkBehavior.isClickEventWithMetaKey
let isClickTargetExternal = LinkBehavior.isClickTargetExternal
let isModifiedClickEvent = LinkBehavior.isModifiedClickEvent
let shouldClickOpenNewTab = LinkBehavior.shouldClickOpenNewTab

let present = option => option->Option.mapOr(false, JsValue.isTruthy)
let displayText = value => typeof(value) === #string ? JsValue.toString(value) : ""
let styleOrUndefined = style => style->Option.getOr(Style.Undefined)

type webAttrs = {hrefAttrs: Typography.hrefAttributes, dataSet: NativeView.dataSet}

let webAttrs = (~download, ~isExternal, ~rel=None) =>
  AppEnv.isWeb
    ? Some({
        hrefAttrs: {
          target: present(download) ? None : isExternal ? Some("blank") : None,
          rel: rel->Option.orElse(isExternal ? Some("noopener noreferrer") : None),
          download,
        },
        dataSet: dict{"noUnderline": NativeView.Text("1")},
      })
    : None

module LinkPeek = {
  type props = {
    href: string,
    onPreviewPress: unit => unit,
    shouldProxy?: bool,
    borderRadius: float,
    children: React.element,
  }

  @react.componentWithProps
  let make = ({href, onPreviewPress, ?shouldProxy, borderRadius, children}: props) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let useInAppBrowser = InAppBrowser.useInAppBrowser()
    <PeekMenu.Root>
      <PeekMenu.Trigger
        preview={PeekMenu.Link({
          url: shouldProxy->Option.getOr(false) ? UrlHelpers.createProxiedUrl(href) : href,
          useInAppBrowser: useInAppBrowser === Some(true),
          browserToolbarColor: Ui.backgroundColor(theme.atoms.bg),
          browserControlsColor: Ui.color(theme.atoms.text_link),
        })}
        borderRadius
        onPreviewPress
      >
        {children}
      </PeekMenu.Trigger>
      <PeekMenu.Menu>
        <PeekMenu.MenuItem id="share" onSelect={() => Sharing.shareUrl(href)->ignore}>
          <PeekMenu.MenuItemIcon
            icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
          />
          <PeekMenu.MenuItemText>
            {React.string(translate(Lingui.msgTag`Share`))}
          </PeekMenu.MenuItemText>
        </PeekMenu.MenuItem>
      </PeekMenu.Menu>
    </PeekMenu.Root>
  }
}

type linkProps = {
  ...LinkBehavior.navigationProps,
  ...Button.variants,
  label: string,
  style?: Style.t,
  hoverStyle?: Style.t,
  overridePresentation?: bool,
  ref?: ReactRef.t<NativeView.node>,
  rel?: string,
  accessibilityHint?: string,
  accessibilityLabel?: string,
  accessibilityRole?: string,
  hitSlop?: Events.hitSlopInput,
  onFocus?: Events.targetedEvent => unit,
  onBlur?: Events.targetedEvent => unit,
}

type props = {...linkProps, children: ReactElements.RenderChild.t<Button.context>}
type nodeProps = {...linkProps, children: React.element}

type buttonOverrides = {
  style: Style.t,
  role: [#link],
  accessibilityRole: [#link],
  href: string,
  onPress: option<Events.gestureResponderEvent => unit>,
  onLongPress: option<Events.gestureResponderEvent => unit>,
}

@val @scope("Object")
external buttonProps: (
  @as(json`{}`) _,
  dict<unknown>,
  buttonOverrides,
  option<webAttrs>,
  {children: ReactElements.RenderChild.t<Button.context>},
) => Button.props = "assign"

@get external borderRadius: dict<unknown> => option<float> = "borderRadius"

@react.componentWithProps
let link = (props: props) => {
  let {
    children,
    to,
    ?action,
    onPress: ?outerOnPress,
    onLongPress: ?outerOnLongPress,
    ?download,
    ?shouldProxy,
    ?overridePresentation,
    ?preferNativeApp,
    ?peek,
    ?rel,
  } = props
  let rest = JsObject.omitBabelRest(
    props,
    [
      "children",
      "to",
      "action",
      "onPress",
      "onLongPress",
      "download",
      "shouldProxy",
      "overridePresentation",
      "preferNativeApp",
      "peek",
      "rel",
    ],
  )
  let {href, isExternal, onPress, onLongPress, openExternally} = useLink({
    to,
    displayText: displayText(children),
    ?action,
    onPress: ?outerOnPress,
    onLongPress: ?outerOnLongPress,
    ?shouldProxy,
    ?overridePresentation,
    ?preferNativeApp,
  })
  let peekEnabled = peek->Option.getOr(false) && AppEnv.isIos && isExternal
  let button = React.jsx(
    Button.\"Button",
    buttonProps(
      rest,
      {
        style: Style.Array([Ui.justifyStart, styleOrUndefined(props.style)]),
        role: #link,
        accessibilityRole: #link,
        href,
        onPress: present(download) ? None : Some(onPress),
        onLongPress: peekEnabled ? None : Some(onLongPress),
      },
      webAttrs(~download, ~isExternal, ~rel),
      {children: children},
    ),
  )
  if peekEnabled {
    let flattened = Ui.flattenStyleObject(styleOrUndefined(props.style))
    let radius = switch flattened->borderRadius {
    | Some(radius) if typeof(radius) === #number => radius
    | _ => 0.
    }
    <LinkPeek href onPreviewPress=openExternally ?shouldProxy borderRadius=radius>
      {button}
    </LinkPeek>
  } else {
    button
  }
}

let \"Link" = link
@module("#/components/Link") external make: React.component<nodeProps> = "Link"

module Render = {
  @module("#/components/Link") external make: React.component<props> = "Link"
}

type inlineFormat = {
  children?: React.element,
  style?: Style.t,
  selectable?: bool,
  label: string,
  accessibilityHint?: string,
  onFocus?: Events.targetedEvent => unit,
  onBlur?: Events.targetedEvent => unit,
  disableUnderline?: bool,
  title?: string,
  numberOfLines?: float,
  emoji?: bool,
  maxFontSizeMultiplier?: float,
}

type inlineProps = {...LinkBehavior.baseProps, ...inlineFormat, overridePresentation?: bool}

type simpleProps = {
  ...inlineFormat,
  testID?: string,
  to: string,
  download?: string,
  shouldProxy?: bool,
  onPress?: Events.linkPress,
  onMouseEnter?: unit => unit,
  onMouseLeave?: unit => unit,
}

type textDefaults = {
  selectable: option<bool>,
  accessibilityHint: string,
  accessibilityLabel: string,
}

type textOverrides = {
  style: Style.t,
  role: [#link],
  onPress: option<Events.gestureResponderEvent => unit>,
  onFocus: Events.targetedEvent => unit,
  onBlur: Events.targetedEvent => unit,
  accessibilityRole: [#link],
  href: string,
}

type longPress = {onLongPress: Events.gestureResponderEvent => unit}
type mouseHandlers = {onMouseEnter: unit => unit, onMouseLeave: unit => unit}

@val @scope("Object")
external inlineTextProps: (
  textDefaults,
  dict<unknown>,
  textOverrides,
  option<longPress>,
  option<mouseHandlers>,
  option<webAttrs>,
  {children: option<React.element>},
) => Typography.props = "assign"

@get @return(nullable) external flattenedColor: dict<unknown> => option<string> = "color"

let inlineStyle = (theme: Ui.theme, flattenedStyle, interacted, disableUnderline) => Style.Array([
  Style.Object(theme.atoms.text_link),
  if interacted && !(disableUnderline->Option.getOr(false)) {
    if AppEnv.isWeb {
      Style.Object(
        dict{
          "outline": JsValue.toUnknown(0),
          "textDecorationLine": JsValue.toUnknown("underline"),
          "textDecorationColor": JsValue.toUnknown(
            flattenedStyle->flattenedColor->Option.getOr(Ui.color(theme.atoms.text_link)),
          ),
        },
      )
    } else {
      Style.Object(dict{})
    }
  } else {
    Style.False
  },
  Style.Object(flattenedStyle),
])

let mouseHandlers = (~onMouseEnter, ~onMouseLeave, ~onInteract, ~onInteractOut) =>
  AppEnv.isWeb
    ? Some({
        onMouseEnter: () => {
          onMouseEnter->Option.forEach(enter => enter())
          onInteract()
        },
        onMouseLeave: () => {
          onMouseLeave->Option.forEach(leave => leave())
          onInteractOut()
        },
      })
    : None

module InlineText = {
  @react.componentWithProps
  let make = (props: inlineProps) => {
    let {
      ?children,
      to,
      ?action,
      ?disableMismatchWarning,
      ?style,
      onPress: ?outerOnPress,
      onLongPress: ?outerOnLongPress,
      ?download,
      ?selectable,
      label,
      ?shareOnLongPress,
      ?disableUnderline,
      ?overridePresentation,
      ?shouldProxy,
      ?preferNativeApp,
    } = props
    let rest = JsObject.omitBabelRest(
      props,
      [
        "children",
        "to",
        "action",
        "disableMismatchWarning",
        "style",
        "onPress",
        "onLongPress",
        "download",
        "selectable",
        "label",
        "shareOnLongPress",
        "disableUnderline",
        "overridePresentation",
        "shouldProxy",
        "preferNativeApp",
      ],
    )
    let theme = Ui.useTheme()
    let {href, isExternal, onPress, onLongPress} = useLink({
      to,
      displayText: children->Option.mapOr("", displayText),
      ?action,
      ?disableMismatchWarning,
      onPress: ?outerOnPress,
      onLongPress: ?outerOnLongPress,
      ?shareOnLongPress,
      ?overridePresentation,
      ?shouldProxy,
      ?preferNativeApp,
    })
    let {
      state: interacted,
      onIn: onInteract,
      onOut: onInteractOut,
    } = UseInteractionState.useInteractionState()
    let flattenedStyle = Ui.flattenStyleObject(styleOrUndefined(style))
    React.jsx(
      Typography.\"Text",
      inlineTextProps(
        {selectable, accessibilityHint: "", accessibilityLabel: label},
        rest,
        {
          style: inlineStyle(theme, flattenedStyle, interacted, disableUnderline),
          role: #link,
          onPress: present(download) ? None : Some(onPress),
          onFocus: event => {
            props.onFocus->Option.forEach(focus => focus(event))
            onInteract()
          },
          onBlur: event => {
            props.onBlur->Option.forEach(blur => blur(event))
            onInteractOut()
          },
          accessibilityRole: #link,
          href,
        },
        Some({onLongPress: onLongPress}),
        mouseHandlers(
          ~onMouseEnter=props.onMouseEnter,
          ~onMouseLeave=props.onMouseLeave,
          ~onInteract,
          ~onInteractOut,
        ),
        webAttrs(~download, ~isExternal),
        {children: children},
      ),
    )
  }
}

let \"InlineLinkText" = InlineText.make

module SimpleInlineText = {
  @react.componentWithProps
  let make = (props: simpleProps) => {
    let {
      ?children,
      to,
      ?style,
      ?download,
      ?selectable,
      label,
      ?disableUnderline,
      ?shouldProxy,
      onPress: ?outerOnPress,
    } = props
    let rest = JsObject.omitBabelRest(
      props,
      [
        "children",
        "to",
        "style",
        "download",
        "selectable",
        "label",
        "disableUnderline",
        "shouldProxy",
        "onPress",
      ],
    )
    let theme = Ui.useTheme()
    let {
      state: interacted,
      onIn: onInteract,
      onOut: onInteractOut,
    } = UseInteractionState.useInteractionState()
    let flattenedStyle = Ui.flattenStyleObject(styleOrUndefined(style))
    let isExternal = UrlHelpers.isExternalUrl(to)
    let href = shouldProxy->Option.getOr(false) ? UrlHelpers.createProxiedUrl(to) : to
    let onPress = event => {
      if !LinkBehavior.stopped(outerOnPress, event) {
        NativeApi.Linking.openURL(href)->ignore
      }
    }
    React.jsx(
      Typography.\"Text",
      inlineTextProps(
        {selectable, accessibilityHint: "", accessibilityLabel: label},
        rest,
        {
          style: inlineStyle(theme, flattenedStyle, interacted, disableUnderline),
          role: #link,
          onPress: Some(onPress),
          onFocus: event => {
            props.onFocus->Option.forEach(focus => focus(event))
            onInteract()
          },
          onBlur: event => {
            props.onBlur->Option.forEach(blur => blur(event))
            onInteractOut()
          },
          accessibilityRole: #link,
          href,
        },
        None,
        mouseHandlers(
          ~onMouseEnter=props.onMouseEnter,
          ~onMouseLeave=props.onMouseLeave,
          ~onInteract,
          ~onInteractOut,
        ),
        webAttrs(~download, ~isExternal),
        {children: children},
      ),
    )
  }
}

let \"SimpleInlineLinkText" = SimpleInlineText.make

type webTextOverrides = {
  to: destination,
  onPress: option<Events.linkPress>,
  children: option<React.element>,
}

@val @scope("Object")
external webTextProps: (dict<unknown>, webTextOverrides) => inlineProps = "assign"

@val @scope("Object")
external nativeTextProps: (dict<unknown>, {children: option<React.element>}) => Typography.props =
  "assign"

module WebOnlyText = {
  @react.componentWithProps
  let make = (props: inlineProps) => {
    let {?children, to, ?onPress} = props
    let rest = JsObject.omitBabelRest(props, ["children", "to", "onPress"])
    if AppEnv.isWeb {
      React.jsx(InlineText.make, webTextProps(rest, {to, onPress, children}))
    } else {
      React.jsx(Typography.\"Text", nativeTextProps(rest, {children: children}))
    }
  }
}

let \"WebOnlyInlineLinkText" = WebOnlyText.make

type tagTriggerOverrides = {
  onPress: Events.linkPress,
  onLongPress: Events.linkPress,
  accessibilityHint: string,
  label: string,
  style: Style.t,
  emoji: bool,
  children: React.element,
}

@val @scope("Object")
external withTagTriggerProps: (
  {to: destination},
  'triggerHostProps,
  tagTriggerOverrides,
) => inlineProps = "assign"
