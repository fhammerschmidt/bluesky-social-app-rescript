module Ui = RescriptUi
module Style = NativeStyle
module Profile = ProfileModeration
module Dm = DmLexicon
module Query = ListMutualGroups

type props = {
  control: DialogTypes.control,
  profile: Profile.view,
  onBlock: unit => promise<unit>,
  currentConvoId?: string,
}

type row = {
  profileDid: string,
  currentConvoId?: string,
  onOptimisticallyRemoveConvo: string => unit,
  onRestoreConvo: string => unit,
}

type safeLog = {message: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"

@module("#/lib/xrpcErrorPolicy")
external matchXrpcError: (
  JsPromise.reason,
  RescriptAtproto.Client.method<'a, 'b>,
) => option<string> = "matchXrpcError"

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module Loader = {
  type props = {size: [#lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

let maxPreviewGroupChats = 3
let toast = text => Ui.Toast.showDefault(React.string(text))
let errorToast = text => Ui.Toast.showText(text, {kind: #error})

let invalidate = (queryClient, profileDid) =>
  ReactQuery.invalidateQueries(
    queryClient,
    {queryKey: Query.createListMutualGroupsQueryKey({subject: profileDid})},
  )->ignore

type groupAction = Remove | Current | Leave
type owner = Viewer | ProfileOwner | Other

module MutualGroupChat = {
  type props = {view: Dm.convo, row: row, style?: Style.t}

  @react.componentWithProps
  let make = (
    {
      view,
      row: {profileDid, ?currentConvoId, onOptimisticallyRemoveConvo, onRestoreConvo},
      ?style,
    }: props,
  ) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let {currentAccount} = SessionContexts.useSession()
    let ownDid = currentAccount->Option.map(account => account.PersistedSchema.did)
    let queryClient = ReactQuery.useQueryClient()
    let convo = Util.parseConvoView(view, ownDid)->Null.toOption
    let convoId = convo->Option.map(convo => convo.Util.view.id)
    let {mutate: leaveConvo, isPending: isLeavePending} = LeaveConversation.useLeaveConvo(
      convoId,
      {
        onSuccess: _ => {
          toast(translate(Lingui.msgTag`Left group chat.`))
          invalidate(queryClient, profileDid)
        },
        onError: error => {
          onRestoreConvo(view.id)
          logError("Error leaving group chat", {message: error})
          let message = if NetworkError.isNetworkError(JsValue.toUnknown(error)) {
            translate(
              Lingui.msgTag`A network error occurred. Please check your internet connection.`,
            )
          } else {
            switch matchXrpcError(error, LeaveConversation.leaveConvo) {
            | Some("InvalidConvo") => translate(Lingui.msgTag`Chat not found.`)
            | Some("OwnerCannotLeave") =>
              translate(Lingui.msgTag`Chat owners cannot leave a group chat.`)
            | _ => translate(Lingui.msgTag`Could not leave chat.`)
            }
          }
          errorToast(message)
        },
      },
    )
    let {
      mutate: removeMembers,
      isPending: isRemovePending,
    } = RemoveFromGroup.useRemoveFromGroupChat(
      convoId,
      {
        onSuccess: _ => {
          toast(translate(Lingui.msgTag`Member removed from group chat.`))
          invalidate(queryClient, profileDid)
        },
        onError: error => {
          onRestoreConvo(view.id)
          logError("Error removing group chat member", {message: error})
          let message = if NetworkError.isNetworkError(JsValue.toUnknown(error)) {
            translate(
              Lingui.msgTag`A network error occurred. Please check your internet connection.`,
            )
          } else {
            switch matchXrpcError(error, RemoveFromGroup.removeMembers) {
            | Some("InvalidConvo") => translate(Lingui.msgTag`Chat not found.`)
            | Some("InsufficientRole") =>
              translate(Lingui.msgTag`You must be a chat owner to remove a member.`)
            | _ => translate(Lingui.msgTag`Could not remove member.`)
            }
          }
          errorToast(message)
        },
      },
    )
    switch convo {
    | Some(convo) if convo.kind === #group =>
      let ownerDid = convo.primaryMember->Option.map(Profile.did)
      let owner = switch ownerDid {
      | Some(did) if Some(did) === ownDid => Viewer
      | Some(did) if did === profileDid => ProfileOwner
      | _ => Other
      }
      let action = switch owner {
      | Viewer => Remove
      | _ if currentConvoId === Some(view.id) => Current
      | _ => Leave
      }
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.gapSm,
          Ui.justifyBetween,
          style->Option.getOr(Style.Undefined),
        ])}
      >
        <NativeView style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
          <AvatarBubbles profiles=convo.members size=40. />
          <NativeView style={Style.Array([Ui.flex1])}>
            <Typography
              style={Style.Array([Ui.textMd, Ui.fontSemiBold])} emoji=true numberOfLines=1.
            >
              {React.string(Util.groupDetails(convo).name)}
            </Typography>
            {switch owner {
            | Viewer =>
              <Typography
                style={Style.Array([Ui.textXs, Style.Object(theme.atoms.text_contrast_medium)])}
              >
                {Lingui.trans(Lingui.msgTag`You own this chat`)}
              </Typography>
            | ProfileOwner =>
              <Typography
                style={Style.Array([Ui.textXs, Style.Object(theme.atoms.text_contrast_medium)])}
              >
                {Lingui.trans(Lingui.msgTag`They own this chat`)}
              </Typography>
            | Other => React.null
            }}
          </NativeView>
        </NativeView>
        {switch action {
        | Remove =>
          <Button
            color=#negative_subtle
            disabled=isRemovePending
            label={translate(Lingui.msgTag`Remove member`)}
            size=#small
            onPress={_ => {
              onOptimisticallyRemoveConvo(view.id)
              removeMembers({members: [profileDid]})
            }}
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Remove member`)}</Button.Text>
            {isRemovePending ? <Button.Icon icon=loaderIcon /> : React.null}
          </Button>
        | Current =>
          <Typography
            style={Style.Array([
              Ui.textSm,
              Ui.fontMedium,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Current chat`)}
          </Typography>
        | Leave =>
          <Button
            color=#secondary
            disabled=isLeavePending
            label={translate(Lingui.msgTag`Leave chat`)}
            size=#small
            onPress={_ => {
              onOptimisticallyRemoveConvo(view.id)
              leaveConvo()
            }}
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Leave chat`)}</Button.Text>
            {isLeavePending ? <Button.Icon icon=loaderIcon /> : React.null}
          </Button>
        }}
      </NativeView>
    | _ => React.null
    }
  }
}

module SeeMoreButton = {
  type props = {label: string, onPress: unit => unit}

  @react.componentWithProps
  let make = ({label, onPress}: props) => {
    let theme = Ui.useTheme()
    <Button.Render
      label
      onPress={_ => onPress()}
      style={Style.Array([Ui.wFull, Ui.borderT, Style.Object(theme.atoms.border_contrast_low)])}
    >
      {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
        <NativeView
          style={Style.Array([
            Ui.flex1,
            Ui.alignCenter,
            Ui.pMd,
            hovered || pressed ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
          ])}
        >
          <Typography
            style={Style.Array([
              Ui.textMd,
              Ui.fontMedium,
              Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_500)}),
            ])}
          >
            {React.string(label)}
          </Typography>
        </NativeView>
      )}
    </Button.Render>
  }
}

type listProps = {
  items: array<Dm.convo>,
  row: row,
  isFetchingNextPage: bool,
  onEndReached: unit => unit,
}

let listStyle = Ui.platform({
  web: Style.Array([Ui.px2xl, Ui.pbMd]),
  native: Style.Array([Ui.px2xl, Ui.ptLg]),
})

let innerContentStyle = Style.Array([Ui.py0])

let innerStyle = Style.Array([
  Ui.py0,
  Style.Object(dict{"maxWidth": JsValue.toUnknown(500), "minWidth": JsValue.toUnknown(200)}),
])

module MutualGroupChatsList = {
  @react.componentWithProps
  let make = ({items, row, isFetchingNextPage, onEndReached}: listProps) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let {gtMobile} = Ui.useBreakpoints()
    let {close} = Dialog.useDialogContext()
    let listHeader = React.useMemo4(() =>
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.justifyBetween,
          Ui.pbLg,
          Style.Object(theme.atoms.bg),
          gtMobile ? Ui.pt2xl : Ui.ptXl,
        ])}
      >
        <Typography style={Style.Array([Ui.textLg, Ui.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Mutual group chats`)}
        </Typography>
        <Button
          label={translate(Lingui.msgTag`Close`)}
          onPress={_ => close(None)}
          color=#secondary
          size=#small
          shape=#round
          style={Style.Object(dict{"margin": JsValue.toUnknown(-8.)})}
        >
          <Button.Icon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
        </Button>
      </NativeView>
    , (theme.atoms.bg, gtMobile, translate, close))
    let listFooter = React.useMemo1(() =>
      isFetchingNextPage
        ? Some(
            <NativeView style={Style.Array([Ui.pyLg, Ui.alignCenter, Ui.justifyCenter])}>
              <Loader size=#lg />
            </NativeView>,
          )
        : None
    , [isFetchingNextPage])
    <Dialog.InnerFlatListView
      data=items
      renderItem={({item, index}) =>
        <MutualGroupChat
          view=item
          row
          style={Style.Array([
            Ui.pyMd,
            index > 0
              ? Style.Array([Ui.borderT, Style.Object(theme.atoms.border_contrast_low)])
              : Style.False,
          ])}
        />}
      keyExtractor={(item, _) => item.Dm.id}
      listHeaderComponent=listHeader
      stickyHeaderIndices=?{AppEnv.isWeb ? Some([0]) : None}
      listFooterComponent=?listFooter
      onEndReached
      onEndReachedThreshold=0.5
      webInnerContentContainerStyle=innerContentStyle
      webInnerStyle=innerStyle
      style=listStyle
    />
  }
}

module MutualGroupChatsDialog = {
  type props = {...listProps, control: DialogTypes.control}

  @react.componentWithProps
  let make = ({control, items, row, isFetchingNextPage, onEndReached}: props) =>
    <Dialog.OuterView control nativeOptions={{fullHeight: true}}>
      <Dialog.HandleView />
      <MutualGroupChatsList items row isFetchingNextPage onEndReached />
    </Dialog.OuterView>
}

type blockMode = Unblock | BlockLabeler | BlockAccount

let blockMode = profile =>
  if (
    Profile.viewer(profile)
    ->Nullable.toOption
    ->Option.mapOr(false, viewer => JsValue.isTruthy(Profile.blocking(viewer)))
  ) {
    Unblock
  } else if (
    Profile.associated(profile)->Option.mapOr(false, associated =>
      JsValue.isTruthy(associated.Profile.labeler)
    )
  ) {
    BlockLabeler
  } else {
    BlockAccount
  }

module Inner = {
  @react.componentWithProps
  let make = ({control, profile, onBlock, ?currentConvoId}: props) => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let mutualGroupChatsControl = Dialog.useDialogControl()
    let openMutualChats = React.useCallback1(
      () => DialogTypes.openControl(mutualGroupChatsControl),
      [mutualGroupChatsControl],
    )
    let (removedConvoIds, dispatch) = ReactState.useLazyDataDispatchState(() => Set.make())
    let profileDid = Profile.did(profile)
    // The original production compiler caches these shared row props, and the
    // FlatList renderItem depends on their identity. A plain record is recreated
    // on unrelated updates even when its callbacks are stable.
    let row = React.useMemo3((): row => {
      profileDid,
      ?currentConvoId,
      onOptimisticallyRemoveConvo: convoId =>
        ReactState.dispatchUpdate(dispatch)(previous => {
          let next = Set.fromIterable(Set.asIterable(previous))
          next->Set.add(convoId)
          next
        }),
      onRestoreConvo: convoId =>
        ReactState.dispatchUpdate(dispatch)(previous => {
          let next = Set.fromIterable(Set.asIterable(previous))
          next->Set.delete(convoId)->ignore
          next
        }),
    }, (profileDid, currentConvoId, dispatch))
    let mode = blockMode(profile)
    let isUnblock = mode === Unblock
    let {
      data,
      isLoading,
      hasNextPage,
      isFetchingNextPage,
      fetchNextPage,
    } = Query.useListMutualGroupsQuery({subject: Some(Profile.did(profile)), enabled: !isUnblock})
    let items = React.useMemo2(() =>
      data
      ->Nullable.toOption
      ->Option.mapOr([], data => data.ReactQuery.pages->Array.flatMap(page => page.Query.convos))
      ->Array.filter(item => !(removedConvoIds->Set.has(item.Dm.id)))
    , (data, removedConvoIds))
    let previewItems = items->Array.slice(~start=0, ~end=maxPreviewGroupChats)
    let hiddenCount = items->Array.length - previewItems->Array.length
    let onEndReached = () => {
      if !isFetchingNextPage && hasNextPage {
        NativeControl.createAwaitGuard(
          _ => fetchNextPage(),
          () => (),
          reason => logError("Failed to load more mutual group chats", {message: reason}),
        )()->ignore
      }
    }
    let label = isUnblock ? translate(Lingui.msgTag`Unblock`) : translate(Lingui.msgTag`Block`)
    <>
      <Dialog.ScrollableInnerView
        label
        style=?{Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(420.)}))->Style.optionalProp}
      >
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Typography
            style={Style.Array([Ui.text2xl, Ui.fontBold, Style.Object(theme.atoms.text)])}
          >
            {isUnblock
              ? Lingui.trans(Lingui.msgTag`Unblock account?`)
              : Lingui.trans(Lingui.msgTag`Block account?`)}
          </Typography>
          <Typography
            style={Style.Array([Ui.textMd, Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {switch mode {
            | Unblock =>
              Lingui.trans(
                Lingui.msgTag`The account will be able to interact with you after unblocking.`,
              )
            | BlockLabeler =>
              Lingui.trans(
                Lingui.msgTag`Blocking will not prevent labels from being applied on your account, but it will stop this account from replying in your threads or interacting with you.`,
              )
            | BlockAccount =>
              Lingui.trans(
                Lingui.msgTag`Blocked accounts cannot reply in your threads, mention you, or otherwise interact with you.`,
              )
            }}
          </Typography>
        </NativeView>
        {previewItems->Array.length > 0
          ? <NativeView style={Style.Array([Ui.ptXl, Ui.gapSm])}>
              <Typography
                style={Style.Array([
                  Ui.textSm,
                  Ui.fontSemiBold,
                  Style.Object(theme.atoms.text_contrast_high),
                ])}
              >
                {Lingui.trans(Lingui.msgTag`Mutual group chats`)}
              </Typography>
              <NativeView
                style={Style.Array([
                  Ui.border,
                  Ui.roundedMd,
                  Ui.overflowHidden,
                  Style.Object(theme.atoms.border_contrast_low),
                ])}
              >
                {previewItems
                ->Array.mapWithIndex((item, index) =>
                  <MutualGroupChat
                    key=item.Dm.id
                    view=item
                    row
                    style={Style.Array([
                      Ui.pMd,
                      index > 0
                        ? Style.Array([Ui.borderT, Style.Object(theme.atoms.border_contrast_low)])
                        : Style.False,
                    ])}
                  />
                )
                ->React.array}
                {hiddenCount > 0 || hasNextPage
                  ? <SeeMoreButton
                      label={hasNextPage
                        ? translate(Lingui.msgTag`See more`)
                        : Lingui.pluralText(
                            Int.toFloat(hiddenCount),
                            {one: "See # more", other: "See # more"},
                          )}
                      onPress=openMutualChats
                    />
                  : ReactElements.falseNode}
              </NativeView>
            </NativeView>
          : ReactElements.falseNode}
        <NativeView style={Style.Array([Ui.pt2xl, Ui.gapSm])}>
          <Button
            disabled=isLoading
            color=?{isUnblock ? None : Some(#negative)}
            size=#large
            label
            onPress={_ => control.close(Some(() => onBlock()->ignore))}
          >
            <Button.Text>
              {isUnblock
                ? Lingui.trans(Lingui.msgTag`Unblock`)
                : Lingui.trans(Lingui.msgTag`Block`)}
            </Button.Text>
            {isLoading ? <Button.Icon icon=loaderIcon /> : React.null}
          </Button>
          <Button
            color=#secondary
            size=#large
            label={translate(Lingui.msgTag`Close dialog`)}
            onPress={_ => DialogTypes.closeControl(control)}
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Cancel`)}</Button.Text>
          </Button>
        </NativeView>
        <Dialog.CloseView />
      </Dialog.ScrollableInnerView>
      <MutualGroupChatsDialog
        control=mutualGroupChatsControl items row isFetchingNextPage onEndReached
      />
    </>
  }
}

@react.componentWithProps
let make = ({control, profile, onBlock, ?currentConvoId}: props) =>
  <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
    <Dialog.HandleView />
    <Inner control profile onBlock ?currentConvoId />
  </Dialog.OuterView>

let \"BlockDialog" = make
