module Style = NativeStyle

type routeParams = {conversation?: string}
type route = {name: string, params: Nullable.t<routeParams>}

type props = {
  children: React.element,
  navigation: ReactNavigation.navigation,
  route: route,
}

@module("#/view/shell/desktop/LeftNav")
external leftNavMinimalWidth: float = "LEFT_NAV_MINIMAL_WIDTH"

@module("#/components/Layout")
external centerColumnWidth: float = "CENTER_COLUMN_WIDTH"

@module("#/components/Layout")
external scrollbarOffset: string = "SCROLLBAR_OFFSET"

@module("#/alf") @scope("atoms") external borderX: Style.t = "border_x"

module LockScroll = {
  type props = {}
  @module("#/components/LockScroll") external make: React.component<props> = "LockScroll"
}

module ScrollProvider = {
  type props = {children: React.element, onScroll: Reanimated.scrollEvent => unit}
  @module("#/lib/ScrollContext") external make: React.component<props> = "ScrollProvider"
}

let transformStyle = (translateX: float, scrollbarOffset: string) => Style.Object(
  dict{
    "transform": JsValue.toUnknown([
      dict{"translateX": JsValue.toUnknown(translateX)},
      dict{"translateX": JsValue.toUnknown(scrollbarOffset)},
    ]),
  },
)

@inline(never)
let readLeftOffset = () => LeftColumnScroll.splitViewLeftScroll

module Inner = {
  type props = {
    children: React.element,
    navigation: ReactNavigation.navigation,
    route: route,
  }

  @react.componentWithProps
  let make = ({children, navigation, route}: props) => {
    let {centerColumnOffset} = RescriptUi.useLayoutBreakpoints()
    let newChatControl = BadgeUi.useDialogControl()
    let theme = RescriptUi.useTheme()
    let isFocused = ReactNavigation.useIsFocused()
    let chatStatus = GetChatStatus.useChatActorStatusQuery()->ReactQuery.fullData
    // Capture the offset object itself, as the original named worklet import did.
    let splitViewLeftScroll = readLeftOffset()
    let onLeftColumnScroll = React.useCallback0(@directive("'worklet'") (
      event: Reanimated.scrollEvent,
    ) => splitViewLeftScroll.current = event.contentOffset["y"])
    let onNewChat = conversation =>
      ReactNavigation.navigateWithParams(
        navigation,
        "MessagesConversation",
        {conversation: conversation},
      )
    let selectedChat = switch route.name {
    | "MessagesConversation" | "MessagesConversationSettings" =>
      route.params->Nullable.toOption->Option.flatMap(params => params.conversation)
    | _ => None
    }

    let halfLeftNavWidth = leftNavMinimalWidth / 2.0
    let leftColumnWidth = 360.0
    let rightColumnWidth = centerColumnWidth - (centerColumnOffset ? halfLeftNavWidth + 30.0 : 0.0)
    let containerWidth = leftColumnWidth + rightColumnWidth
    let translateX = centerColumnOffset ? halfLeftNavWidth : halfLeftNavWidth / 2.0
    let border = Style.Object(theme.atoms.border_contrast_low)
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.flexRow,
        RescriptUi.mxAuto,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(containerWidth)}),
        transformStyle(translateX, scrollbarOffset),
      ])}
    >
      {isFocused ? <LockScroll /> : React.null}
      <MessagesSplitViewContext side=#left>
        <NativeView
          style={Style.Array([
            RescriptUi.borderL,
            border,
            Style.Object(dict{"width": JsValue.toUnknown(leftColumnWidth)}),
          ])}
        >
          <ChatList.HeaderView newChatControl chatStatus />
          <ScrollProvider onScroll=onLeftColumnScroll>
            <ChatList.ChatListView newChatControl ?selectedChat chatStatus />
          </ScrollProvider>
          <NewChatDialog onNewChat control=newChatControl />
        </NativeView>
      </MessagesSplitViewContext>
      <MessagesSplitViewContext side=#right>
        <NativeView
          style={Style.Array([
            borderX,
            border,
            Style.Object(dict{"width": JsValue.toUnknown(rightColumnWidth)}),
          ])}
        >
          {children}
        </NativeView>
      </MessagesSplitViewContext>
    </NativeView>
  }
}

@react.componentWithProps
let make = ({children, navigation, route}: props) => {
  let {rightNavVisible} = RescriptUi.useLayoutBreakpoints()
  let aa = AgeAssuranceUi.useAgeAssurance()
  if !AppEnv.isWeb || !rightNavVisible || aa.state.access !== aa.access.full {
    children
  } else {
    <Inner navigation route>{children}</Inner>
  }
}

let renderMessagesSplitViewLayout = props => React.jsx(make, props)
