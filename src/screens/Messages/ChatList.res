module Style = NativeStyle
module Screen = ChatListScreenUi
module Ui = RescriptUi

type chatProps = {
  selectedChat?: string,
  newChatControl: BadgeUi.dialogControl,
  chatStatus: option<GetChatStatus.status>,
}

type headerProps = {newChatControl: BadgeUi.dialogControl, chatStatus: option<GetChatStatus.status>}

let isChatDisabled = chatStatus =>
  chatStatus->Option.mapOr(false, (status: GetChatStatus.status) => status.chatDisabled)

let renderItem = ({item}: NativeControls.FlatList.item<Screen.chatItem>) =>
  switch item {
  | Conversation({conversation, selected}) => <ChatListItem convo=conversation selected />
  }

let keyExtractor = item =>
  switch item {
  | Screen.Conversation({conversation}) => conversation.id
  }

module ChatSettingsMenu = {
  type props = {
    action: [#navigate | #push],
    children: ThreadHeaderUi.InlineMenu.triggerProps => React.element,
  }

  @react.componentWithProps
  let make = ({action, children}: props) => {
    let {translate} = Lingui.useLingui()
    let navigation = ReactNavigation.useNavigation()
    let markChats = UpdateAllRead.useUpdateAllRead(
      #accepted,
      {
        onMutate: () =>
          DmMessageActionUi.toastWithOptions(
            translate(Lingui.msgTag`Marked all chats as read`),
            {kind: #success},
          ),
        onError: _ =>
          DmMessageActionUi.toastWithOptions(
            translate(Lingui.msgTag`Failed to mark all chats as read`),
            {kind: #error},
          ),
      },
    )
    let markAllChatsRead = markChats.mutate
    let markRequests = UpdateAllRead.useUpdateAllRead(
      #request,
      {
        onMutate: () =>
          DmMessageActionUi.toastWithOptions(
            translate(Lingui.msgTag`Marked all requests as read`),
            {kind: #success},
          ),
        onError: _ =>
          DmMessageActionUi.toastWithOptions(
            translate(Lingui.msgTag`Failed to mark all requests as read`),
            {kind: #error},
          ),
      },
    )
    let markAllRequestsRead = markRequests.mutate
    <ThreadHeaderUi.InlineMenu.Root>
      <ThreadHeaderUi.InlineMenu.Trigger label={translate(Lingui.msgTag`Chat options`)} children />
      <ThreadHeaderUi.InlineMenu.Outer>
        <ThreadHeaderUi.InlineMenu.Item
          label={translate(Lingui.msgTag`Mark all chats as read`)}
          onPress={() => markAllChatsRead()->JsValue.toUnknown}
        >
          <Screen.MenuItemIcon icon={SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded"} />
          <ThreadHeaderUi.InlineMenu.ItemText>
            {translate(Lingui.msgTag`Mark all chats as read`)}
          </ThreadHeaderUi.InlineMenu.ItemText>
        </ThreadHeaderUi.InlineMenu.Item>
        <ThreadHeaderUi.InlineMenu.Item
          label={translate(Lingui.msgTag`Mark all requests as read`)}
          onPress={() => markAllRequestsRead()->JsValue.toUnknown}
        >
          <Screen.MenuItemIcon icon={SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded"} />
          <ThreadHeaderUi.InlineMenu.ItemText>
            {translate(Lingui.msgTag`Mark all requests as read`)}
          </ThreadHeaderUi.InlineMenu.ItemText>
        </ThreadHeaderUi.InlineMenu.Item>
        <ThreadHeaderUi.InlineMenu.Item
          label={translate(Lingui.msgTag`Chat settings`)}
          onPress={() =>
            switch action {
            | #navigate =>
              ReactNavigation.navigate(navigation, "MessagesSettings")->JsValue.toUnknown
            | #push => ReactNavigation.pushRoute(navigation, "MessagesSettings")->JsValue.toUnknown
            }}
        >
          <Screen.MenuItemIcon
            icon={SvgIconSettingsGear2.\"SettingsGear2_Stroke2_Corner0_Rounded"}
          />
          <ThreadHeaderUi.InlineMenu.ItemText>
            {translate(Lingui.msgTag`Chat settings`)}
          </ThreadHeaderUi.InlineMenu.ItemText>
        </ThreadHeaderUi.InlineMenu.Item>
      </ThreadHeaderUi.InlineMenu.Outer>
    </ThreadHeaderUi.InlineMenu.Root>
  }
}

module HeaderView = {
  type props = headerProps

  @react.componentWithProps
  let make = ({newChatControl, chatStatus}: props) => {
    let {translate} = Lingui.useLingui()
    let {gtMobile} = Ui.useBreakpoints()
    let requireEmail = UseRequireEmailVerification.useRequireEmailVerification()
    let {isWithinSplitView} = ConvoHeaderUi.useSplitView()
    let action = isWithinSplitView ? #navigate : #push
    let requestCount =
      GetUnreadCounts.useUnreadCountsQuery()
      ->ReactQuery.observedDataNullable
      ->Nullable.toOption
      ->Option.flatMap(GetUnreadCounts.unreadRequestCount)
      ->Option.getOr(0.0)
    let openChatControl = React.useCallback1(
      () => BadgeUi.openDialog(newChatControl),
      [newChatControl],
    )
    let wrappedOpenChatControl = requireEmail(
      openChatControl,
      ~config=Screen.verificationInstructions("new-chat"),
    )

    let settings = mobile =>
      <ChatSettingsMenu action>
        {({props}: ThreadHeaderUi.InlineMenu.triggerProps) =>
          React.jsx(
            Screen.triggerButton,
            FormControlProps.merge(
              dict{},
              props,
              dict{
                "label": JsValue.toUnknown(translate(Lingui.msgTag`Chat options`)),
                "size": JsValue.toUnknown("small"),
                ...mobile ? dict{"variant": JsValue.toUnknown("ghost")} : dict{},
                "color": JsValue.toUnknown("secondary"),
                "shape": JsValue.toUnknown("round"),
                "style": JsValue.toUnknown(Style.Array([Ui.justifyCenter])),
                "children": JsValue.toUnknown(
                  <Screen.ButtonIcon
                    icon={SvgIconSettingsGear2.\"SettingsGear2_Stroke2_Corner0_Rounded"}
                    size=?{mobile ? Some(#lg) : None}
                  />,
                ),
              },
            ),
          )}
      </ChatSettingsMenu>
    <LayoutHeaderUi.Outer>
      {gtMobile
        ? <>
            <LayoutHeaderUi.Content align=#left>
              <LayoutHeaderUi.TitleText>
                {Lingui.trans(Lingui.msgTag`Chats`)}
              </LayoutHeaderUi.TitleText>
            </LayoutHeaderUi.Content>
            <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
              <InboxRequests count=requestCount variant="solid" action />
              {settings(false)}
              {isChatDisabled(chatStatus)
                ? React.null
                : <Screen.Button
                    label={translate(Lingui.msgTag`New chat`)}
                    color=#primary
                    size=#small
                    shape=#round
                    onPress=wrappedOpenChatControl
                  >
                    <Screen.ButtonIcon
                      icon={SvgIconMessage.\"MessagePlus_Stroke2_Corner0_Rounded"}
                    />
                  </Screen.Button>}
            </NativeView>
          </>
        : <>
            <LayoutHeaderUi.MenuButton />
            <LayoutHeaderUi.Content align=#left>
              <LayoutHeaderUi.TitleText>
                {Lingui.trans(Lingui.msgTag`Chats`)}
              </LayoutHeaderUi.TitleText>
            </LayoutHeaderUi.Content>
            <InboxRequests count=requestCount variant="ghost" />
            <LayoutHeaderUi.Slot>{settings(true)}</LayoutHeaderUi.Slot>
          </>}
    </LayoutHeaderUi.Outer>
  }
}

let \"Header" = HeaderView.make

module ChatListView = {
  type props = chatProps

  @react.componentWithProps
  let make = ({?selectedChat, newChatControl, chatStatus}: props) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let aa = AgeAssuranceUi.useAgeAssurance()
    let scrollElRef: ProfileSectionUi.listRef = React.useRef(Nullable.null)
    let {isWithinSplitView} = ConvoHeaderUi.useSplitView()
    let openChatControl = React.useCallback1(
      () => BadgeUi.openDialog(newChatControl),
      [newChatControl],
    )
    let requireEmail = UseRequireEmailVerification.useRequireEmailVerification()
    let wrappedOpenChatControl = requireEmail(
      openChatControl,
      ~config=Screen.verificationInstructions("new-chat"),
    )
    let initialNumToRender = Screen.useInitialNumToRender({minItemHeight: 80.0})
    let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
    let kind = aa.flags.groupChatDisabled ? #direct : #all
    let query = ListConversations.useListConvosQuery(Some({status: #accepted, kind}))
    let {
      data,
      isLoading,
      isFetchingNextPage,
      hasNextPage,
      fetchNextPage,
      isError,
      error,
      refetch,
    }: ReactQuery.infiniteQueryResult<GroupChatQueryTypes.page> = query
    let inboxQuery = ListConversations.useListConvosQuery(Some({status: #request, kind}))
    let refetchInbox = inboxQuery.refetch
    Screen.useRefreshOnFocus(refetch)
    Screen.useRefreshOnFocus(refetchInbox)
    let conversations = React.useMemo2(() => {
      switch data {
      | Nullable.Value(data) =>
        data.pages
        ->Array.flatMap(page => page.convos)
        ->Array.map(conversation => Screen.Conversation({
          conversation,
          selected: Some(conversation.id) === selectedChat,
        }))
      | _ => []
      }
    }, (data, selectedChat))
    let onRefresh = React.useCallback3(
      () => Screen.refreshWithGuard(setIsPTRing, () => Promise.all([refetch(), refetchInbox()])),
      (refetch, refetchInbox, setIsPTRing),
    )
    let onEndReached = Screen.useOnEndReached(
      ~isFetchingNextPage,
      ~hasNextPage,
      ~isError,
      ~fetchNextPage,
    )
    let restoredRef = React.useRef(false)
    let onSoftReset = React.useCallback3(() => {
      scrollElRef.current
      ->Nullable.toOption
      ->Option.forEach(list =>
        AddMembersFlowUi.scrollToOffset(list, {animated: Screen.isNative, offset: 0.0})
      )
      if isWithinSplitView {
        LeftColumnScroll.splitViewLeftScroll := 0.
        restoredRef.current = true
      }
      NativeControl.createAwaitGuard(
        _ => refetch(),
        () => (),
        reason =>
          DmStatusUi.logError(
            "Failed to refresh conversations",
            {message: JsValue.toUnknown(reason)},
          ),
      )()->ignore
    }, (scrollElRef, refetch, isWithinSplitView))
    let onContentSizeChange = React.useCallback2((_width: float, height: float) => {
      if isWithinSplitView && !restoredRef.current {
        let offset = LeftColumnScroll.splitViewLeftScroll.contents
        if offset > 0.0 && height >= offset {
          scrollElRef.current
          ->Nullable.toOption
          ->Option.forEach(list => AddMembersFlowUi.scrollToOffset(list, {offset, animated: false}))
          restoredRef.current = true
        }
      }
    }, (isWithinSplitView, scrollElRef))
    let isScreenFocused = ReactNavigation.useIsFocused()
    React.useEffect2(
      () => isScreenFocused ? Some(Screen.listenSoftReset(onSoftReset)) : None,
      (onSoftReset, isScreenFocused),
    )
    let phase = Screen.content(conversations, isLoading, isError)
    switch phase {
    | Loading | LoadFailed | Empty =>
      <LayoutHeaderUi.Center
        style=?{Style.optionalProp(
          Ui.web(Style.Object(dict{"minHeight": JsValue.toUnknown("100%")})),
        )}
      >
        {switch phase {
        | Loading => <ChatListSkeleton />
        | LoadFailed => Screen.emptyError(~theme, ~translate, ~error, ~refetch)
        | Empty if isWithinSplitView =>
          <Screen.EmptyState
            message={translate(Lingui.msgTag`Inbox empty`)}
            icon={EmptyStateUi.componentIcon(SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded_Large")}
            iconSize=#"4xl"
            textStyle={Style.Object(theme.atoms.text)}
            iconColor={theme.atoms.text->Ui.color}
            style={Ui.web(
              Style.Array([
                Screen.hFull,
                Ui.justifyCenter,
                Style.Object(dict{"paddingBottom": JsValue.toUnknown(120)}),
              ]),
            )}
          />
        | Empty =>
          <Screen.EmptyState
            message={translate(Lingui.msgTag`Say hi to someone`)}
            icon={EmptyStateUi.componentIcon(
              SvgIconBubble.\"BubbleSmile_Stroke2_Corner2_Rounded_Large",
            )}
            iconSize=#"4xl"
            textStyle={Style.Object(theme.atoms.text)}
            iconColor={theme.atoms.text->Ui.color}
            button=?{isChatDisabled(chatStatus)
              ? None
              : Some(Screen.newChatButton(translate, wrappedOpenChatControl))}
            style={Style.Array([
              Screen.hFull,
              Style.Object(dict{"paddingTop": JsValue.toUnknown("20%")}),
            ])}
          />
        | Rows => React.null
        }}
      </LayoutHeaderUi.Center>
    | Rows =>
      <Screen.List
        ref=scrollElRef
        data=conversations
        renderItem
        keyExtractor
        refreshing=isPTRing
        onRefresh
        onEndReached
        listHeaderComponent=?{isChatDisabled(chatStatus)
          ? Some(
              <ChatDisabled
                shape=#banner style={Style.Array([isWithinSplitView ? Screen.mbSm : Style.False])}
              />,
            )
          : None}
        listFooterComponent={Screen.footer(
          ~isFetchingNextPage,
          ~error,
          ~fetchNextPage,
          ~hasNextPage,
        )}
        onEndReachedThreshold={Screen.isNative ? 1.5 : 0.0}
        onContentSizeChange
        initialNumToRender
        windowSize=11
        desktopFixedHeight=true
        sideBorders=false
        disableFullWindowScroll=isWithinSplitView
        style={isWithinSplitView
          ? Style.Array([
              Ui.wFull,
              Ui.web(
                Style.Object(
                  dict{
                    "scrollbarWidth": JsValue.toUnknown("thin"),
                    "scrollbarColor": JsValue.toUnknown(
                      theme.palette->Ui.contrast100 ++ " transparent",
                    ),
                  },
                ),
              ),
            ])
          : Style.False}
        contentContainerStyle={isWithinSplitView && !isChatDisabled(chatStatus)
          ? Screen.pySm
          : Style.False}
      />
    }
  }
}

let \"ChatList" = ChatListView.make

module ScreenInner = {
  @react.componentWithProps
  let make = ({navigation, route}: Screen.screenProps) => {
    let {isWithinSplitView} = ConvoHeaderUi.useSplitView()
    let {translate} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let newChatControl = BadgeUi.useDialogControl()
    let chatStatus = GetChatStatus.useChatActorStatusQuery()->ReactQuery.fullData
    let pushToConversation =
      route.params->Nullable.toOption->Option.flatMap(params => params.pushToConversation)
    let pushToNewGroupChat =
      route.params->Nullable.toOption->Option.flatMap(params => params.pushToNewGroupChat)
    let (startNewChatInGroupChat, setStartNewChatInGroupChat) = ReactState.useBoolState(false)
    React.useEffect2(() => {
      switch pushToConversation {
      | Some(conversation) if conversation !== "" =>
        ReactNavigation.navigateWithParams(
          navigation,
          "MessagesConversation",
          {Screen.conversation: conversation},
        )
        ReactNavigation.setParams(navigation, {Screen.pushToConversation: None})
      | _ => ()
      }
      None
    }, (navigation, pushToConversation))
    Screen.usePollOnFocus()
    let onNewChat = React.useCallback1(
      conversation =>
        ReactNavigation.navigateWithParams(
          navigation,
          "MessagesConversation",
          {Screen.conversation: conversation},
        ),
      [navigation],
    )
    let openChatControl = React.useCallback1(() => {
      setStartNewChatInGroupChat(false)
      BadgeUi.openDialog(newChatControl)
    }, [newChatControl])
    let requireEmail = UseRequireEmailVerification.useRequireEmailVerification()
    let wrappedOpenChatControl = requireEmail(
      openChatControl,
      ~config=Screen.verificationInstructions("new-chat"),
    )
    let openGroupChatControl = React.useCallback1(() => {
      setStartNewChatInGroupChat(true)
      BadgeUi.openDialog(newChatControl)
    }, [newChatControl])
    let wrappedOpenGroupChatControl = requireEmail(
      openGroupChatControl,
      ~config=Screen.verificationInstructions("new-group-chat"),
    )
    let openGroupChat = MessageComposerUi.useNonReactiveCallback(wrappedOpenGroupChatControl)
    React.useEffect3(() => {
      if JsValue.isTruthy(pushToNewGroupChat) {
        let timeout = Timer.setTimeout(() => {
          openGroupChat()
          if Screen.isWeb {
            let url = Url.make(BrowserLocation.location->BrowserLocation.href)
            Url.delete(Url.searchParams(url), "pushToNewGroupChat")
            BrowserLocation.replaceState(
              Null.null,
              "",
              Url.pathname(url) ++ Url.search(url) ++ Url.hash(url),
            )
          } else {
            ReactNavigation.setParams(navigation, {Screen.pushToNewGroupChat: None})
          }
        }, 100.0)
        Some(() => Timer.clearTimeout(timeout))
      } else {
        None
      }
    }, (navigation, pushToNewGroupChat, openGroupChat))
    let dialog =
      <NewChatDialog
        onNewChat
        control=newChatControl
        startInGroupChat=startNewChatInGroupChat
        onClose={() => setStartNewChatInGroupChat(false)}
      />
    if isWithinSplitView {
      <>
        <Screen.EmptyState
          message={translate(Lingui.msgTag`Say hi to someone`)}
          icon={EmptyStateUi.componentIcon(
            SvgIconBubble.\"BubbleSmile_Stroke2_Corner2_Rounded_Large",
          )}
          iconSize=#"4xl"
          textStyle={Style.Object(theme.atoms.text)}
          iconColor={theme.atoms.text->Ui.color}
          button=?{isChatDisabled(chatStatus)
            ? None
            : Some(Screen.newChatButton(translate, wrappedOpenChatControl))}
          style={Style.Array([Screen.hFull, Ui.justifyCenter, Screen.pb5xl])}
        />
        {dialog}
      </>
    } else {
      <LayoutHeaderUi.Screen testID="messagesScreen">
        <HeaderView newChatControl chatStatus />
        <ChatListView newChatControl chatStatus />
        {dialog}
      </LayoutHeaderUi.Screen>
    }
  }
}

let \"MessagesScreenInner" = ScreenInner.make

@react.componentWithProps
let \"MessagesScreen" = ({navigation, route}: Screen.screenProps) => {
  let {translate} = Lingui.useLingui()
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  let aa = AgeAssuranceUi.useAgeAssurance()
  <AgeRestrictedScreen
    screenTitle={translate(Lingui.msgTag`Chats`)}
    infoText={copy.chatsInfoText}
    rightHeaderSlot={aa.flags.chatDisabled
      ? React.null
      : <Screen.SettingsLink
          to="/messages/settings"
          label={translate(Lingui.msgTag`Chat settings`)}
          size=#small
          color=#secondary
        >
          <Screen.ButtonText>{Lingui.trans(Lingui.msgTag`Chat settings`)}</Screen.ButtonText>
        </Screen.SettingsLink>}
  >
    <ScreenInner navigation route />
  </AgeRestrictedScreen>
}
