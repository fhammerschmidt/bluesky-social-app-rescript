module State = ConvoStateTypes
module Style = NativeStyle
module Screen = ConversationScreenUi
module Ui = RescriptUi

module Header = {
  type props = {count?: float, hasMoreRequests?: bool}

  @react.componentWithProps
  let make = ({?count, ?hasMoreRequests}: props) =>
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>
          {switch (count, hasMoreRequests) {
          | (None, _) => Lingui.trans(Lingui.msgTag`Requests to join`)
          | (Some(count), Some(true)) =>
            Lingui.trans(
              Lingui.msg({
                message: `${Lingui.pluralOtherText(count, {other: "#+ requests to join"})}`,
                comment: "Displayed when there are more requests to join a group chat than have been loaded",
              }),
            )
          | (Some(count), _) =>
            Lingui.trans(
              Lingui.msg({
                message: `${Lingui.pluralWithZero(
                    count,
                    {
                      zero: "No requests to join",
                      one: "# request to join",
                      other: "# requests to join",
                    },
                  )}`,
              }),
            )
          }}
        </LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot />
    </LayoutHeaderUi.Outer>
}

module AcceptButton = {
  type props = {disabled?: bool, onPress: unit => unit}

  @react.componentWithProps
  let make = ({?disabled, onPress}: props) => {
    let {translate} = Lingui.useLingui()
    <Screen.Button
      label={translate(Lingui.msgTag`Accept join request`)}
      size=#small
      color=#primary
      ?disabled
      onPress
    >
      <Screen.ButtonText>
        {Lingui.trans(
          Lingui.msg({
            message: "Accept",
            comment: "Accept a request to join a chat",
            context: "button",
          }),
        )}
      </Screen.ButtonText>
    </Screen.Button>
  }
}

module RejectButton = {
  @react.componentWithProps
  let make = ({?disabled, onPress}: AcceptButton.props) => {
    let {translate} = Lingui.useLingui()
    <Screen.Button
      label={translate(Lingui.msgTag`Reject join request`)}
      size=#small
      color=#secondary
      ?disabled
      onPress
    >
      <Screen.ButtonText>
        {Lingui.trans(
          Lingui.msg({
            message: "Reject",
            comment: "Reject a request to join a chat",
            context: "button",
          }),
        )}
      </Screen.ButtonText>
    </Screen.Button>
  }
}

let requestCount = data =>
  switch data {
  | Nullable.Value(pages: ReactQuery.infiniteData<ListJoinRequests.page>) =>
    pages.pages->Array.reduce(0.0, (total, page) =>
      total + Int.toFloat(page.requests->Array.length)
    )
  | _ => 0.0
  }

let showMutationError = (reason, action, translate) => {
  let fallback = switch action {
  | #approve => translate(Lingui.msgTag`Failed to accept join request`)
  | #reject => translate(Lingui.msgTag`Failed to reject join request`)
  }
  let message = if NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
    translate(Lingui.msgTag`A network error occurred. Please check your internet connection.`)
  } else {
    switch (
      action,
      Screen.matchError(reason, action === #approve ? Screen.approve : Screen.reject),
    ) {
    | (_, Some(#InvalidConvo)) => translate(Lingui.msgTag`Conversation not found.`)
    | (#approve, Some(#InsufficientRole)) =>
      translate(Lingui.msgTag`Only admins can accept join requests.`)
    | (#reject, Some(#InsufficientRole)) =>
      translate(Lingui.msgTag`Only admins can reject join requests.`)
    | (#approve, Some(#MemberLimitReached)) =>
      translate(Lingui.msgTag`The member limit has been reached.`)
    | _ => fallback
    }
  }
  DmMessageActionUi.toastWithOptions(message, {kind: #error})
}

module JoinRequestsList = {
  @react.component
  let make = (~convo: Util.convoWithDetails) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let moderationOpts = DmInfoPanelUi.useModerationOpts()->Nullable.toOption
    let bottomBarOffset = Screen.useBottomBarOffset()
    let {currentAccount} = DmEmojiUi.useSession()
    let navigation = ReactNavigation.useNavigation()
    let queryClient = ReactQuery.useQueryClient()
    let inviteLinkControl = BadgeUi.useDialogControl()
    let convoId = convo.view.id
    let getRemainingRequestCount = () =>
      ReactQuery.getQueryData(
        queryClient,
        ListJoinRequests.createListJoinRequestsQueryKey({convoId: convoId}),
      )->requestCount
    let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
    let (footerHeight, setFooterHeight) = ReactState.useFloatState(0.0)
    let owner = convo.primaryMember
    let isOwner = switch (owner, currentAccount) {
    | (Some(owner), Nullable.Value(account)) => ProfileModeration.did(owner) === account.did
    | _ => false
    }
    let query = ListJoinRequests.useListJoinRequestsQuery({convoId: Some(convoId)})
    let {
      data,
      isPending,
      isError,
      hasNextPage,
      fetchNextPage,
      isFetchingNextPage,
      refetch,
    }: ReactQuery.infiniteQueryResult<ListJoinRequests.page> = query
    let items = switch data {
    | Nullable.Value(data) =>
      data.pages->Array.flatMap(page => page.requests->Array.map(request => request.requestedBy))
    | _ => []
    }
    let count = requestCount(data)
    let approveMutation = JoinRequestMutations.useJoinRequestMutation(
      #approve,
      Some(convoId),
      {
        onSuccess: _ => {
          PostUi.metric(
            analytics,
            "groupchat:owner:joinRequest:accept",
            dict{"convoId": JsValue.toUnknown(convoId)},
          )
          DmMessageActionUi.toast(translate(Lingui.msgTag`Request approved.`))
          if getRemainingRequestCount() < 1.0 {
            ReactNavigation.replaceWithParams(
              navigation,
              "MessagesConversationSettings",
              {Screen.conversation: convoId},
            )
          }
        },
        onError: reason => showMutationError(reason, #approve, translate),
      },
    )
    let approveJoinRequest = approveMutation.mutate
    let isApprovePending = approveMutation.isPending
    let rejectMutation = JoinRequestMutations.useJoinRequestMutation(
      #reject,
      Some(convoId),
      {
        onSuccess: _ => {
          PostUi.metric(
            analytics,
            "groupchat:owner:joinRequest:reject",
            dict{"convoId": JsValue.toUnknown(convoId)},
          )
          DmMessageActionUi.toast(translate(Lingui.msgTag`Request rejected.`))
          if getRemainingRequestCount() < 1.0 {
            ReactNavigation.replaceWithParams(
              navigation,
              "MessagesConversationSettings",
              {Screen.conversation: convoId},
            )
          }
        },
        onError: reason => showMutationError(reason, #reject, translate),
      },
    )
    let rejectJoinRequest = rejectMutation.mutate
    let isRejectPending = rejectMutation.isPending
    let isMutating = isApprovePending || isRejectPending
    let renderItem = ({item}: NativeControls.FlatList.item<ProfileModeration.view>) =>
      switch moderationOpts {
      | None => React.null
      | Some(moderationOpts) =>
        <NativeView style={Style.Array([Ui.relative, Ui.flex1, Ui.pLg])}>
          <NativeView style={Style.Array([Ui.flexRow, Ui.alignStart, Ui.gapMd])}>
            <ProfileCardMain.LinkView
              profile=item
              children={ReactElements.RenderChild.node(
                <ProfileCardMain.AvatarView
                  profile=item moderationOpts size=44.0 disabledPreview=true
                />,
              )}
            />
            <NativeView>
              <ProfileCardMain.NameView profile=item moderationOpts />
              <ProfileCardMain.HandleView profile=item />
              <NativeView style={Style.Array([Ui.mtXs])}>
                <KnownFollowers profile=item moderationOpts minimal=true showIfEmpty=true />
              </NativeView>
              <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm, Ui.mtMd])}>
                <AcceptButton
                  disabled=isMutating
                  onPress={() => approveJoinRequest({member: ProfileModeration.did(item)})}
                />
                <RejectButton
                  disabled=isMutating
                  onPress={() => rejectJoinRequest({member: ProfileModeration.did(item)})}
                />
              </NativeView>
            </NativeView>
          </NativeView>
        </NativeView>
      }
    let footer =
      <NativeView
        onLayout={event => setFooterHeight(event.nativeEvent["layout"].height)}
        style={Style.Array([
          Ui.absolute,
          Ui.left0,
          Ui.right0,
          Style.Object(dict{"bottom": JsValue.toUnknown(0)}),
          Ui.pxXl,
          Ui.borderT,
          Style.Object(theme.atoms.bg),
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(
            dict{
              "paddingTop": JsValue.toUnknown(Screen.pyLg.paddingTop),
              "paddingBottom": JsValue.toUnknown(Screen.pyLg.paddingBottom + bottomBarOffset),
            },
          ),
        ])}
      >
        <Screen.Button
          label={translate(Lingui.msgTag`Edit invite link`)}
          size=#large
          color=#primary
          onPress={() => DmInfoPanelUi.rawOpen(inviteLinkControl)()}
          style={Style.Array([Ui.wFull])}
        >
          <Screen.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Edit invite link", context: "button"}))}
          </Screen.ButtonText>
        </Screen.Button>
      </NativeView>
    let onEndReached = () => {
      if !isFetchingNextPage && hasNextPage && !isError {
        NativeControl.createAwaitGuard(
          _ => fetchNextPage(),
          () => (),
          reason =>
            DmStatusUi.logError(
              "Failed to load more join requests",
              {message: JsValue.toUnknown(reason)},
            ),
        )()->ignore
      }
    }
    let onRefresh = () => {
      setIsPTRing(true)
      NativeControl.createAwaitGuard(
        _ => refetch(),
        () => setIsPTRing(false),
        reason => {
          DmStatusUi.logError(
            "Failed to refresh group chat requests",
            {message: JsValue.toUnknown(reason)},
          )
          setIsPTRing(false)
        },
      )()->ignore
    }
    if isError {
      <>
        <Header count hasMoreRequests=hasNextPage />
        <NativeView
          style={Style.Array([Ui.flex1, Ui.alignCenter, Ui.justifyCenter, Ui.gapSm, Ui.pLg])}
        >
          {React.jsx(
            SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("3xl"),
              "fill": JsValue.toUnknown(theme.atoms.text_contrast_high->Ui.color),
            },
          )}
          <Ui.Text
            style={Style.Array([
              Ui.leadingSnug,
              Ui.textCenter,
              DmInfoPanelUi.pxLg,
              Ui.textMd,
              Style.Object(theme.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Unable to fetch join requests.`)}
          </Ui.Text>
          <Screen.Button
            color=#primary
            label={translate(Lingui.msgTag`Press to retry`)}
            onPress=onRefresh
            disabled=isPTRing
            size=#large
            style={Style.Array([Ui.mtMd])}
          >
            <Screen.ButtonText>{Lingui.trans(Lingui.msgTag`Retry`)}</Screen.ButtonText>
            <DmStatusUi.PendingIcon
              icon={isPTRing
                ? DmStatusUi.loaderIcon
                : SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
            />
          </Screen.Button>
        </NativeView>
      </>
    } else {
      <>
        <Header count hasMoreRequests=hasNextPage />
        <Screen.RequestList
          data=items
          keyExtractor=ProfileModeration.did
          renderItem
          listEmptyComponent={isPending
            ? Some(
                <NativeView
                  style={Style.Array([Ui.flex1, Ui.alignCenter, Ui.justifyCenter, Ui.py4xl])}
                >
                  <Screen.Loader size=#xl />
                </NativeView>,
              )
            : None}
          contentContainerStyle={isOwner ? Some({paddingBottom: footerHeight}) : None}
          scrollIndicatorInsets={isOwner ? Some({bottom: footerHeight}) : None}
          refreshing=isPTRing
          onEndReached
          onRefresh
          keyboardDismissMode=#"on-drag"
          sideBorders=false
          desktopFixedHeight=true
        />
        {isOwner ? footer : React.null}
        {switch (owner, moderationOpts) {
        | (Some(owner), Some(moderationOpts)) =>
          <InviteLinkDialog convo control=inviteLinkControl owner isOwner moderationOpts />
        | _ => React.null
        }}
      </>
    }
  }
}

module JoinRequestsInner = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let state = ConvoProvider.useConvo()
    let navigation = ReactNavigation.useNavigation()
    switch state {
    | State.ErrorState({error}) =>
      <>
        <Header />
        <Screen.ErrorView
          title={translate(Lingui.msgTag`Something went wrong`)}
          message={translate(Lingui.msgTag`We couldn’t load this conversation’s join requests`)}
          onRetry={() => error.retry()}
        />
      </>
    | _ =>
      let convo = switch state {
      | UninitializedState({convo}) | InitializingState({convo}) => convo
      | ReadyState({convo})
      | BackgroundedState({convo})
      | SuspendedState({convo})
      | DisabledState({convo}) =>
        Some(convo)
      | ErrorState(_) => None
      }
      switch convo {
      | None =>
        <>
          <Header />
          <NativeView style={Style.Array([Ui.flex1, Ui.alignCenter, Ui.justifyCenter])}>
            <Screen.Loader size=#xl />
          </NativeView>
        </>
      | Some(convo) if convo.kind === #group => <JoinRequestsList convo />
      | Some(_) =>
        <Screen.ErrorView
          title={translate(Lingui.msgTag`Wrong kind of conversation`)}
          message={translate(Lingui.msgTag`This screen is only available for group conversations.`)}
          onGoBack={() => Screen.goBack(navigation, #replace)}
        />
      }
    }
  }
}

module ScreenInner = {
  @react.componentWithProps
  let make = ({route}: Screen.props) => {
    let convoId = route.params.conversation
    <LayoutHeaderUi.Screen>
      <ConvoProvider key=convoId convoId>
        <JoinRequestsInner />
      </ConvoProvider>
    </LayoutHeaderUi.Screen>
  }
}

@react.componentWithProps
let \"MessagesJoinRequestsScreen" = (props: Screen.props) => {
  let {translate} = Lingui.useLingui()
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  <AgeRestrictedScreen
    screenTitle={translate(Lingui.msgTag`Requests to join`)} infoText={copy.chatsInfoText}
  >
    <ScreenInner route={props.route} />
  </AgeRestrictedScreen>
}
