module State = ConvoStateTypes
module Items = GroupSystemMessages
module Style = NativeStyle

type props = {
  hasScrolled: bool,
  setHasScrolled: bool => unit,
  footer?: Null.t<React.element>,
  hasAcceptOverride?: bool,
  transparentHeaderHeight?: float,
}

type contentInset = {top: option<float>}
type visiblePosition = {minIndexForVisible: int}

type listProps = {
  ref: ProfileSectionUi.listRef,
  data: array<Items.item>,
  renderItem: NativeControls.FlatList.item<Items.item> => React.element,
  keyExtractor: Items.item => string,
  disableFullWindowScroll: bool,
  disableVirtualization: bool,
  initialNumToRender: int,
  maxToRenderPerBatch: int,
  keyboardDismissMode: [#interactive],
  keyboardShouldPersistTaps: [#handled],
  maintainVisibleContentPosition: visiblePosition,
  removeClippedSubviews: bool,
  sideBorders: bool,
  onContentSizeChange: (float, float) => unit,
  onStartReached: unit => unit,
  onScrollToIndexFailed: unit => unit,
  showsVerticalScrollIndicator: bool,
  scrollEventThrottle: int,
  @as("ListHeaderComponent") listHeaderComponent: React.element,
  renderScrollComponent: NativeKeyboardController.scrollHostProps => React.element,
  contentContainerStyle: Style.t,
  @as("ListFooterComponent") listFooterComponent: React.element,
  style: Style.t,
  pointerEvents: [#none | #auto],
  contentInset: contentInset,
  scrollIndicatorInsets: contentInset,
}

let maintainVisibleContentPosition: visiblePosition = {minIndexForVisible: 0}

let paddingBottom = if AppEnv.isWeb {
  0.0
} else if AppEnv.isAndroid {
  MessageComposerUi.tokens.space.md
} else {
  MessageComposerUi.tokens.space.lg
}

let contentContainerStyle = Style.Object(dict{"paddingBottom": JsValue.toUnknown(paddingBottom)})

module List = {
  @module("#/view/com/util/List") external make: React.component<listProps> = "List"
}

@module("#/state/queries/post")
external useGetPost: unit => MessageSend.postArgs => promise<option<RescriptAtproto.PostView.t>> =
  "useGetPost"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

module MaybeLoader = {
  type props = {isLoading: bool}

  @react.componentWithProps
  let make = ({isLoading}: props) =>
    <NativeView
      style={Style.Object(
        dict{
          "height": JsValue.toUnknown(50.0),
          "width": JsValue.toUnknown("100%"),
          "alignItems": JsValue.toUnknown("center"),
          "justifyContent": JsValue.toUnknown("center"),
        },
      )}
    >
      {isLoading ? <ConversationScreenUi.Loader size=#xl /> : React.null}
    </NativeView>
}

let neighborView = message =>
  if (
    LexiconBindings.isType(DmLexicon.messageView, message) ||
    LexiconBindings.isType(MessageItemUi.deletedMessage, message)
  ) {
    Null.make(JsValue.toUnknown(message))
  } else {
    Null.null
  }

let getNeighborMessage = (items, index) =>
  switch items->Array.get(index) {
  | Some(Items.Message({message})) | Some(PendingMessage({message})) => neighborView(message)
  | Some(DeletedMessage({message})) => neighborView(message)
  | _ => Null.null
  }

// FlatList requires a failure callback when scrollToIndex is provided.
let onScrollToIndexFailed = () => ()

type loadingProps = {loading: option<bool>}
type footerState = Loading | NewChat | Request | Standard

let getFooterState = (convoState: State.activeState, hasAcceptOverride) => {
  let isRequest =
    ConvoSendingPolicy.convoStatus(convoState.convo.view) === "request" &&
      hasAcceptOverride !== Some(true)
  switch (
    convoState.convo.kind,
    isRequest,
    convoState.items->Array.length,
    convoState.isFetchingHistory,
  ) {
  | (#group, true, _, _) => Request
  | (_, _, 0, true) => Loading
  | (_, _, 0, false) => NewChat
  | (_, true, _, _) => Request
  | _ => Standard
  }
}

module ConversationFooter = {
  type props = {
    convoState: State.activeState,
    hasAcceptOverride?: bool,
    children: loadingProps => React.element,
  }

  @react.componentWithProps
  let make = ({convoState, ?hasAcceptOverride, children}: props) =>
    switch getFooterState(convoState, hasAcceptOverride) {
    | Loading => children({loading: Some(true)})
    | NewChat | Standard => children({loading: None})
    | Request => <ChatStatusInfo convoState />
    }
}

module Composer = {
  type props = {
    textInputId: string,
    onSendMessage: (
      string,
      option<MessageInputEmbed.messageEmbedState>,
      option<State.message>,
    ) => promise<unit>,
    messageEmbed: option<MessageInputEmbed.messageEmbedState>,
    setEmbed: option<string> => unit,
    loading?: bool,
  }

  @react.componentWithProps
  let make = ({textInputId, onSendMessage, messageEmbed, setEmbed, ?loading}: props) => {
    let handleSendMessage = useNonReactiveCallback((message, embed, replyTo) =>
      onSendMessage(message, embed, replyTo)->ignore
    )
    <MessageComposer textInputId onSendMessage=handleSendMessage messageEmbed setEmbed ?loading>
      <MessageInputReply />
      <MessageInputEmbed embed=messageEmbed setEmbed />
    </MessageComposer>
  }
}

// Native VirtualizedList passes a superset of ScrollViewProps, then clones the
// returned element with its ref and cells. Retain all of those foreign props.
module ChatScrollComponent = {
  type props = {
    inputHeight: Reanimated.sharedValue<float>,
    ref: ReactRef.t<Reanimated.scrollView>,
  }

  type inputHeightOverride = {inputHeight: Reanimated.sharedValue<float>}
  external foreignProps: dict<unknown> => props = "%identity"

  @react.componentWithProps
  let make = (props: props) => {
    let scrollEdgeRef = ExpoScrollEdgeEffect.useScrollEdgeEffectRef()
    let {bottom: bottomInset} = NativeSafeArea.useInsets()
    let {chatScrollOffset} = MessageComposerLayout.getMessageComposerKeyboardOffsets(bottomInset)
    let offset = AppEnv.isIos ? chatScrollOffset : AppEnv.isAndroid ? bottomInset : 0.0
    let inputHeight = props.inputHeight
    let extraContentPadding = Reanimated.useDerivedValue(@directive("'worklet'") () =>
      inputHeight->Reanimated.get + offset
    )
    let nativeProps = JsObject.omitBabelRest(props, ["ref", "inputHeight"])
    let defaults = dict{
      "ref": JsValue.toUnknown(ReactRefInterop.mergeRefs([scrollEdgeRef, props.ref])),
      "automaticallyAdjustContentInsets": JsValue.toUnknown(false),
      "keyboardDismissMode": JsValue.toUnknown("interactive"),
      "keyboardLiftBehavior": JsValue.toUnknown("always"),
      "extraContentPadding": JsValue.toUnknown(extraContentPadding),
      "offset": JsValue.toUnknown(offset),
    }
    let raw = if AppEnv.isWeb {
      JsObject.copyOwnEnumerableTo(defaults, nativeProps)
      defaults
    } else {
      JsObject.assignOne(defaults, nativeProps)
    }
    React.jsx(NativeKeyboardController.rawChatScrollView, raw)
  }

  // This is the one open native JSX spread, not an app-owned prop builder.
  let render = (nativeProps, inputHeight) => {
    let raw = dict{}
    let override: inputHeightOverride = {inputHeight: inputHeight}
    let raw = if AppEnv.isWeb {
      JsObject.copyOwnEnumerableTo(raw, nativeProps)
      JsObject.copyOwnEnumerableTo(raw, override)
      raw
    } else {
      JsObject.assignTwo(raw, nativeProps, override)
    }
    React.jsx(make, foreignProps(raw))
  }
}

@react.componentWithProps
let make = (
  {hasScrolled, setHasScrolled, ?footer, ?hasAcceptOverride, ?transparentHeaderHeight}: props,
) => {
  let ax = PostUi.useAnalytics()
  let convoState = ConvoProvider.useConvoActive()
  // Facets are resolved by the appview, including the public fallback.
  let appviewClient = ListQueryContext.useAppviewClient()
  let session = ListQueryContext.useSession()
  let hasSession = ListQueryContext.sessionHasSession(session)
  let accountDid = session.currentAccount->Nullable.toOption->Option.map(account => account.did)
  let getPost = useGetPost()
  let getJoinLinkPreview = JoinLinks.useGetJoinLinkPreview()
  let {embed: messageEmbed, setEmbed} = MessageInputEmbed.useMessageEmbed()
  let theme = RescriptUi.useTheme()

  let textInputId = "chat-input-" ++ React.useId()
  let flatListRef: ProfileSectionUi.listRef = React.useRef(Nullable.null)
  let (expandedGroups, setExpandedGroups) = React.useState(() => Set.make())
  let onToggleGroup = React.useCallback0(key =>
    setExpandedGroups(previous => {
      let next = JsSet.copy(previous)
      if next->Set.has(key) {
        next->Set.delete(key)->ignore
      } else {
        next->Set.add(key)->ignore
      }
      next
    })
  )
  let renderItems = React.useMemo1(
    () => Items.groupSystemMessages(convoState.items),
    [convoState.items],
  )
  let {
    newMessagesPill,
    listOpacity,
    footerOpacity,
    inputHeightUI,
    inputHeightJS,
    onInputLayout,
    pendingSendScroll,
    onContentSizeChange,
    onStartReached,
    onScroll,
    scrollToEndOnPress,
  } = UseMessageListScroll.useMessageListScroll({
    hasScrolled,
    setHasScrolled,
    flatListRef,
    convoState,
    renderItems,
  })

  let {bottom: bottomInset} = NativeSafeArea.useInsets()
  let {stickyViewClosedOffset} = MessageComposerLayout.getMessageComposerKeyboardOffsets(
    bottomInset,
  )
  let onSendMessage = ReactState.useCallback9((text, embedState, reply) =>
    MessageSend.send(
      {
        appviewClient,
        convoState,
        getPost,
        getJoinLinkPreview,
        hasSession,
        accountDid,
        analytics: ax,
        beforeSend: () => {
          if !hasScrolled {
            setHasScrolled(true)
          }
          pendingSendScroll.current = true
        },
      },
      text,
      embedState,
      reply,
    )
  , (
    appviewClient,
    convoState,
    getPost,
    getJoinLinkPreview,
    hasSession,
    hasScrolled,
    setHasScrolled,
    ax,
    accountDid,
  ))

  // Reply taps only scroll to already loaded messages.
  let scrollToMessage = useNonReactiveCallback(messageId => {
    let index = renderItems->Array.findIndex(item =>
      switch item {
      | Message({message}) | PendingMessage({message}) => message.id === messageId
      | DeletedMessage({message}) => message.id === messageId
      | _ => false
      }
    )
    if index === -1 {
      false
    } else {
      ax->PostUi.metric(
        "chat:message:reply:tap",
        dict{"convoId": JsValue.toUnknown(convoState.convo.view.id)},
      )
      switch flatListRef.current {
      | Nullable.Value(list) =>
        AddMembersFlowUi.scrollToIndex(list, {index, viewPosition: 0.3, animated: true})
      | _ => ()
      }
      true
    }
  })

  let isGroupChat = convoState.convo.kind === #group
  let relatedProfiles = convoState.relatedProfiles
  let renderItem = React.useCallback5(({item, index}: NativeControls.FlatList.item<Items.item>) =>
    switch item {
    | ...State.messageItem as message =>
      <MessageItem
        item=message
        isGroupChat
        prevMessage={getNeighborMessage(renderItems, index - 1)}
        nextMessage={getNeighborMessage(renderItems, index + 1)}
        relatedProfiles
      />
    | DeletedMessage(_) => <RescriptUi.Text>{React.string("Deleted message")}</RescriptUi.Text>
    | ...State.systemItem as message => <SystemMessageItem item=message relatedProfiles />
    | ...Items.groupItem as group =>
      <SystemMessageGroup
        item=group
        expanded={expandedGroups->Set.has(Items.key(group :> Items.item))}
        onToggle=onToggleGroup
        relatedProfiles
      />
    | SystemMessageDateDivider({sentAt}) => <DateDivider date=sentAt />
    | ...State.failureItem as error => <MessageListError item=error />
    }
  , (renderItems, isGroupChat, relatedProfiles, expandedGroups, onToggleGroup))

  let renderScrollComponent = React.useCallback1(
    props => ChatScrollComponent.render(props, inputHeightUI),
    [inputHeightUI],
  )
  let animatedListStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"opacity": JsValue.toUnknown(listOpacity->Reanimated.get)},
  ))
  let animatedFooterStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"opacity": JsValue.toUnknown(footerOpacity->Reanimated.get)},
  ))
  // The actual native and web List components are memoized; retain the
  // original React Compiler identities for their expensive row/visual props.
  let headerConvo = convoState.hasAllHistory ? Some(convoState.convo) : None
  let listHeaderComponent = React.useMemo2(() => <>
    <MaybeLoader isLoading={convoState.isFetchingHistory} />
    {switch headerConvo {
    | Some(convo) =>
      switch convo.kind {
      | #group => <MessagesListGroupInfoPanel convo />
      | #direct => <MessagesListInfoPanel convo />
      }
    | None => React.null
    }}
  </>, (convoState.isFetchingHistory, headerConvo))
  let footerHeight = AppEnv.isWeb ? MessageComposerUi.tokens.space.md + inputHeightJS : 0.0
  let listFooterComponent = React.useMemo1(
    () =>
      <NativeView
        style=?{Style.optionalProp(
          RescriptUi.web(Style.Object(dict{"height": JsValue.toUnknown(footerHeight)})),
        )}
      />,
    [footerHeight],
  )
  let scrollbarColor = AppEnv.isWeb ? RescriptUi.contrast100(theme.palette) : ""
  let listStyle = React.useMemo1(() => Style.Array([
    RescriptUi.web(
      Style.Object(
        dict{
          "scrollbarWidth": JsValue.toUnknown("thin"),
          "scrollbarColor": JsValue.toUnknown(`${scrollbarColor} transparent`),
          "scrollbarGutter": JsValue.toUnknown("stable"),
        },
      ),
    ),
  ]), [scrollbarColor])
  let (contentInset, scrollIndicatorInsets) = React.useMemo1(
    () => (
      ({top: transparentHeaderHeight}: contentInset),
      ({top: transparentHeaderHeight}: contentInset),
    ),
    [transparentHeaderHeight],
  )
  <InviteLinkDialogProvider convo={Some(convoState.convo)}>
    <MessageReplies scrollToMessage>
      <MessageOverlays>
        <NativeKeyboardController.GestureArea
          interpolator=#ios
          offset={Math.round(inputHeightJS)}
          style={Style.Array([RescriptUi.flex1])}
        >
          <Reanimated.View style={Style.Array([RescriptUi.flex1, animatedListStyle])}>
            <ScrollContext onScroll>
              <List
                ref=flatListRef
                data=renderItems
                renderItem
                keyExtractor=Items.key
                disableFullWindowScroll=true
                disableVirtualization=true
                initialNumToRender={AppEnv.isNative ? 32 : 62}
                maxToRenderPerBatch={AppEnv.isWeb ? 32 : 62}
                keyboardDismissMode=#interactive
                keyboardShouldPersistTaps=#handled
                maintainVisibleContentPosition
                removeClippedSubviews=false
                sideBorders=false
                onContentSizeChange
                onStartReached
                onScrollToIndexFailed
                showsVerticalScrollIndicator={!AppEnv.isAndroid}
                scrollEventThrottle=100
                listHeaderComponent
                renderScrollComponent
                contentContainerStyle
                listFooterComponent
                style=listStyle
                pointerEvents={hasScrolled ? #auto : #none}
                contentInset
                scrollIndicatorInsets
              />
            </ScrollContext>
          </Reanimated.View>
          <KeyboardStickyView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.bottom0,
              RescriptUi.left0,
              RescriptUi.right0,
            ])}
            onLayout=onInputLayout
            minimumOffset={AppEnv.isWeb ? 0.0 : bottomInset}
            offset={{closed: AppEnv.isIos ? stickyViewClosedOffset : 0.0, opened: 0.0}}
          >
            {switch footer {
            | Some(Null.Value(footer)) => footer
            | _ =>
              <Reanimated.View style=animatedFooterStyle>
                <ConversationFooter convoState ?hasAcceptOverride>
                  {({loading}) =>
                    <Composer textInputId onSendMessage messageEmbed setEmbed ?loading />}
                </ConversationFooter>
              </Reanimated.View>
            }}
          </KeyboardStickyView>
        </NativeKeyboardController.GestureArea>
        {switch newMessagesPill {
        | UseMessageListScroll.Showing(_) => <NewMessagesPill onPress={Some(scrollToEndOnPress)} />
        | Hidden(_) => React.null
        }}
      </MessageOverlays>
    </MessageReplies>
  </InviteLinkDialogProvider>
}

let \"MessagesList" = make
