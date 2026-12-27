module State = ConvoStateTypes
module Style = NativeStyle

type contentPhase = Waiting | Active | ChatDisabled

type readyProps = {
  hasScrolled: bool,
  setHasScrolled: bool => unit,
  convo: Null.t<Util.convoWithDetails>,
  phase: contentPhase,
}

module InnerReady = {
  @react.componentWithProps
  let make = ({hasScrolled, setHasScrolled, convo, phase}: readyProps) => {
    let navigation = ReactNavigation.useNavigation()
    let {top: topInset} = NativeSafeArea.useInsets()
    let (headerHeight, setHeaderHeight) = ReactState.useFloatState(0.0)
    let onHeaderLayout = (event: NativeEvents.sizeEvent) =>
      setHeaderHeight(event.nativeEvent["layout"].height)
    let {params}: ReactNavigation.route<ConversationScreenUi.params> = ReactNavigation.useRoute()
    let {needsEmailVerification} = RequestUi.useEmail()
    let emailDialogControl = RequestUi.useEmailControl()

    let unreadRequestCount = switch convo {
    | Null.Value(convo) if convo.kind === #group =>
      switch LexiconBindings.asType(DmLexicon.groupConvo, convo.view.kind) {
      | Nullable.Value(details) => ChatListItemUi.unreadJoinRequestCount(details)->Option.getOr(0.0)
      | _ => 0.0
      }
    | _ => 0.0
    }
    let convoId = convo->Null.toOption->Option.map(convo => convo.view.id)
    let {mutate: markJoinRequestsRead} = MarkJoinRequestRead.useMarkJoinRequestsRead(convoId)

    let maybeBlockForEmailVerification = MessageComposerUi.useNonReactiveCallback(() => {
      if needsEmailVerification {
        // Defer this until after the navigator's state listener closes dialogs.
        Timer.setTimeoutDefault(() =>
          RequestUi.openEmail(
            emailDialogControl,
            {
              id: RequestUi.verify,
              instructions: [
                React.jsxKeyed(
                  Lingui.transComponent,
                  Lingui.msgTag`Before you can message another user, you must first verify your email.`,
                  ~key="pre-compose",
                  (),
                ),
              ],
              onCloseWithoutVerifying: () => ConversationScreenUi.goBack(navigation, #navigate),
            },
          )
        )->ignore
      }
    })
    React.useEffect1(() => {
      maybeBlockForEmailVerification()
      None
    }, [maybeBlockForEmailVerification])

    let primaryMember =
      ProfileShadow.useMaybeProfileShadow(
        convo->Null.toOption->Option.flatMap(convo => convo.primaryMember)->Nullable.fromOption,
      )->Nullable.toOption
    let moderationOpts = DmInfoPanelUi.useModerationOpts()->Nullable.toOption
    let primaryMemberModeration = React.useMemo2(() =>
      switch (primaryMember, moderationOpts) {
      | (Some(member), Some(options)) => Some(ProfileModeration.moderate(member, options))
      | _ => None
      }
    , (primaryMember, moderationOpts))
    let header = <MessagesListHeader convo />
    let footer = switch (phase, convo, primaryMember, primaryMemberModeration) {
    | (ChatDisabled, _, _, _) => <ChatDisabled />
    | (_, Null.Value(convo), Some(recipient), Some(moderation))
      if convo.kind === #group
        ? ProfileModeration.blockCause(moderation)
          ->Option.map(cause => cause.kind === #blocking)
          ->Option.getOr(false)
        : ProfileModeration.blocked(moderation) =>
      <MessagesListBlockedFooter
        recipient convoId={convo.view.id} isGroup={convo.kind === #group} moderation
      />
    | (_, Null.Value(convo), _, _) if convo.kind === #group =>
      switch (convo->Util.groupDetails).lockStatus {
      | "locked" => <ChatLocked convo />
      | "locked-permanently" => <ChatEnded convo />
      | _ => React.null
      }
    | _ => React.null
    }
    <>
      {RescriptUi.isLiquidGlass
        ? <ExpoScrollEdgeEffect.Header
            edge=#top
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.wFull,
              RescriptUi.z10,
              Style.Object(dict{"paddingTop": JsValue.toUnknown(topInset)}),
            ])}
            onLayout=onHeaderLayout
          >
            {header}
          </ExpoScrollEdgeEffect.Header>
        : <NativeView onLayout=onHeaderLayout>{header}</NativeView>}
      {switch (phase, convo) {
      | (Active | ChatDisabled, Null.Value(convo))
        if convo.kind === #group && unreadRequestCount > 0.0 =>
        <RequestStatus
          top=headerHeight
          count=unreadRequestCount
          onDismiss={() => markJoinRequestsRead()}
          onPress={() => {
            markJoinRequestsRead()
            ReactNavigation.navigateWithParams(
              navigation,
              "MessagesJoinRequests",
              {ConversationScreenUi.conversation: convo.view.id},
            )
          }}
        />
      | _ => React.null
      }}
      {switch phase {
      | Waiting => React.null
      | Active | ChatDisabled =>
        <ConversationScreenUi.MessagesList
          hasScrolled
          setHasScrolled
          hasAcceptOverride={JsValue.isTruthy(params.accept)}
          transparentHeaderHeight={RescriptUi.isLiquidGlass ? headerHeight : 0.0}
          footer
        />
      }}
    </>
  }
}

module Inner = {
  @react.component
  let make = (~convoId) => {
    let convoState = ConvoProvider.useConvo()
    let {translate} = Lingui.useLingui()
    let {currentAccount} = DmEmojiUi.useSession()
    let isFocused = ReactNavigation.useIsFocused()
    let {top: topInset} = NativeSafeArea.useInsets()
    let convoData =
      ConversationQueries.useConvoQuery({convoId: convoId})->ReactQuery.fullNullableData
    ConversationScreenUi.useViewportZoomLock({enabled: isFocused})
    let convo = switch convoData {
    | Nullable.Value(data) =>
      Util.parseConvoView(
        data,
        currentAccount->Nullable.toOption->Option.map(account => account.did),
      )
    | _ => Null.null
    }
    let (hasScrolled, setHasScrolled) = ReactState.useBoolState(false)
    let status = State.statusTag(convoState)
    let (previousStatus, setPreviousStatus) = ReactState.useStringState(status)
    if previousStatus !== status {
      setPreviousStatus(status)
      if status === "initializing" {
        setHasScrolled(false)
      }
    }
    switch convoState {
    | State.ErrorState({error}) =>
      <>
        <LayoutHeaderUi.Center
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.isLiquidGlass
              ? Style.Object(dict{"paddingTop": JsValue.toUnknown(topInset)})
              : Style.False,
          ])}
        >
          <MessagesListHeader convo />
        </LayoutHeaderUi.Center>
        <ConversationScreenUi.ErrorView
          title={translate(Lingui.msgTag`Something went wrong`)}
          message={translate(Lingui.msgTag`We couldn't load this conversation`)}
          onRetry={() => error.retry()}
        />
      </>
    | _ =>
      let phase = switch convoState {
      | State.DisabledState(_) => ChatDisabled
      | ReadyState(_) | BackgroundedState(_) | SuspendedState(_) => Active
      | _ => Waiting
      }
      <LayoutHeaderUi.Center style={Style.Array([RescriptUi.flex1])}>
        <NativeView style={Style.Array([RescriptUi.flex1])}>
          <InnerReady convo hasScrolled setHasScrolled phase />
        </NativeView>
      </LayoutHeaderUi.Center>
    }
  }
}

@react.componentWithProps
let \"MessagesConversationScreenInner" = ({route}: ConversationScreenUi.props) => {
  let convoId = route.params.conversation
  let {setCurrentConvoId} = CurrentConvoId.useCurrentConvoId()
  ReactNavigation.useFocusEffectCleanup(React.useCallback2(() => {
      setCurrentConvoId(Some(convoId))
      () => setCurrentConvoId(None)
    }, (convoId, setCurrentConvoId)))
  <LayoutHeaderUi.Screen
    minimalShell=true
    testID="convoScreen"
    noInsetTop={RescriptUi.isLiquidGlass}
    style=?{Style.optionalProp(
      RescriptUi.web(
        Style.Array([Style.Object(dict{"minHeight": JsValue.toUnknown(0)}), RescriptUi.flex1]),
      ),
    )}
  >
    <ExpoScrollEdgeEffect.Provider>
      <ConvoProvider key=convoId convoId>
        <Inner convoId />
      </ConvoProvider>
    </ExpoScrollEdgeEffect.Provider>
  </LayoutHeaderUi.Screen>
}

module ScreenInner = {
  let make = \"MessagesConversationScreenInner"
}

@react.componentWithProps
let \"MessagesConversationScreen" = (props: ConversationScreenUi.props) => {
  let {translate} = Lingui.useLingui()
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  <AgeRestrictedScreen
    screenTitle={translate(Lingui.msgTag`Conversation`)} infoText={copy.chatsInfoText}
  >
    <ScreenInner route={props.route} />
  </AgeRestrictedScreen>
}
