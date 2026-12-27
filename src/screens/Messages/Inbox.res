module Style = NativeStyle
module Screen = ChatListScreenUi

let keyExtractor = item =>
  switch item {
  | Screen.Incoming({view}) => view.id
  | Outgoing({view}) => view.convoId
  }

let renderItem = ({item}: NativeControls.FlatList.item<Screen.requestItem>) =>
  switch item {
  | Incoming({view}) => <IncomingRequestListItem convo=view />
  | Outgoing({view}) => <OutgoingRequestListItem convo=view />
  }

module MarkAsReadHeaderButton = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let mutation = UpdateAllRead.useUpdateAllRead(
      #request,
      {
        onMutate: () =>
          DmMessageActionUi.toastWithOptions(
            translate(Lingui.msgTag`Marked all as read`),
            {kind: #success},
          ),
        onError: _ =>
          DmMessageActionUi.toastWithOptions(
            translate(Lingui.msgTag`Failed to mark all requests as read`),
            {kind: #error},
          ),
      },
    )
    let markAllRead = mutation.mutate
    <Screen.Button
      label={translate(Lingui.msgTag`Mark all as read`)}
      size=#small
      color=#secondary
      onPress={() => markAllRead()}
    >
      <Screen.ButtonIcon icon={SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"} />
      <Screen.ButtonText>{Lingui.trans(Lingui.msgTag`Mark all as read`)}</Screen.ButtonText>
    </Screen.Button>
  }
}

module RequestList = {
  type props = {
    query: ReactQuery.infiniteQueryResult<ListConversationRequests.page>,
    conversations: array<Screen.requestItem>,
  }

  @react.componentWithProps
  let make = ({query, conversations}: props) => {
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let navigation = ReactNavigation.useNavigation()
    let {isWithinSplitView} = ConvoHeaderUi.useSplitView()
    Screen.usePollOnFocus()
    let initialNumToRender = Screen.useInitialNumToRender({minItemHeight: 130.0})
    let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
    let {isLoading, isFetchingNextPage, hasNextPage, fetchNextPage, isError, error, refetch} = query
    Screen.useRefreshOnFocus(refetch)
    let onRefresh = React.useCallback2(
      () => Screen.refreshWithGuard(setIsPTRing, refetch),
      (refetch, setIsPTRing),
    )
    let onEndReached = Screen.useOnEndReached(
      ~isFetchingNextPage,
      ~hasNextPage,
      ~isError,
      ~fetchNextPage,
    )
    let phase = Screen.content(conversations, isLoading, isError)
    switch phase {
    | Loading | LoadFailed | Empty =>
      <LayoutHeaderUi.Center
        style=?{Style.optionalProp(RescriptUi.web(Style.Array([Screen.hFull])))}
      >
        {switch phase {
        | Loading => <ChatListSkeleton />
        | LoadFailed => Screen.emptyError(~theme, ~translate, ~error, ~refetch)
        | Empty =>
          <Screen.EmptyState
            message={translate(
              Lingui.msg({
                message: "Inbox zero!",
                comment: "Title message shown in chat requests inbox when it's empty",
              }),
            )}
            icon={EmptyStateUi.componentIcon(SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded_Large")}
            iconSize=#"4xl"
            textStyle={Style.Object(theme.atoms.text)}
            iconColor={theme.atoms.text->RescriptUi.color}
            button=?{isWithinSplitView
              ? None
              : Some({
                  label: translate(Lingui.msgTag`Back to Chats`),
                  text: translate(Lingui.msgTag`Back`),
                  onPress: () => ConversationScreenUi.goBack(navigation, #navigate),
                  size: #small,
                  color: #secondary,
                  icon: SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded",
                })}
            style={RescriptUi.web(
              Style.Array([Screen.hFull, RescriptUi.justifyCenter, Screen.pb5xl]),
            )}
          />
        | Rows => React.null
        }}
      </LayoutHeaderUi.Center>
    | Rows =>
      <Screen.List
        data=conversations
        renderItem
        keyExtractor
        refreshing=isPTRing
        onRefresh
        onEndReached
        listFooterComponent={Screen.footer(
          ~isFetchingNextPage,
          ~error,
          ~fetchNextPage,
          ~hasNextPage,
        )}
        onEndReachedThreshold={Screen.isNative ? 1.5 : 0.0}
        initialNumToRender
        windowSize=11
        desktopFixedHeight=true
        sideBorders=false
        contentContainerStyle={Style.Array([RescriptUi.web(Screen.pySm)])}
      />
    }
  }
}

module ScreenInner = {
  @react.component
  let make = () => {
    let query = ListConversationRequests.useListConvoRequests(None)
    let data = query.data
    let conversations = React.useMemo1(() => {
      switch data {
      | Nullable.Value(data) =>
        let items = []
        for page of Array.asIterable(data.pages) {
          for item of Array.asIterable(page.requests) {
            switch LexiconBindings.asType(ListConversationRequests.convoSchema, item) {
            | Nullable.Value(view) => items->Array.push(Screen.Incoming({view: view}))->ignore
            | _ =>
              switch LexiconBindings.asType(Screen.outgoingSchema, item) {
              | Nullable.Value(view) => items->Array.push(Screen.Outgoing({view: view}))->ignore
              | _ => ()
              }
            }
          }
        }
        items
      | _ => []
      }
    }, [data])
    let unread =
      GetUnreadCounts.useUnreadCountsQuery()
      ->ReactQuery.observedDataNullable
      ->Nullable.toOption
      ->Option.flatMap(GetUnreadCounts.unreadRequestCount)
      ->Option.getOr(0.0)
    <LayoutHeaderUi.Screen testID="messagesInboxScreen">
      <LayoutHeaderUi.Outer>
        <LayoutHeaderUi.BackButton />
        <LayoutHeaderUi.Content align=#left>
          <LayoutHeaderUi.TitleText>
            {Lingui.trans(Lingui.msgTag`Chat requests`)}
          </LayoutHeaderUi.TitleText>
        </LayoutHeaderUi.Content>
        {unread > 0.0 ? <MarkAsReadHeaderButton /> : <LayoutHeaderUi.Slot />}
      </LayoutHeaderUi.Outer>
      <RequestList query conversations />
    </LayoutHeaderUi.Screen>
  }
}

let \"MessagesInboxScreenInner" = ScreenInner.make

@react.component
let \"MessagesInboxScreen" = () => {
  let {translate} = Lingui.useLingui()
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  <AgeRestrictedScreen
    screenTitle={translate(Lingui.msgTag`Chat requests`)} infoText={copy.chatsInfoText}
  >
    <ScreenInner />
  </AgeRestrictedScreen>
}
