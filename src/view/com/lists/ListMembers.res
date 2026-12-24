module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@tag("kind")
type item =
  | @as("loading") Loading({@as("_reactKey") reactKey: string})
  | @as("empty") Empty({@as("_reactKey") reactKey: string})
  | @as("error") Error({@as("_reactKey") reactKey: string})
  | @as("load_more_error") LoadMoreError({@as("_reactKey") reactKey: string})
  | @as("list_item") ListItem({listItem: RescriptAtproto.Graph.listItemView})

let loadingItem = Loading({reactKey: "__loading__"})
let emptyItem = Empty({reactKey: "__empty__"})
let errorItem = Error({reactKey: "__error__"})
let loadMoreErrorItem = LoadMoreError({reactKey: "__load_more_error__"})

@react.component
let make = (
  ~list,
  ~style: option<Style.t>=?,
  ~scrollElRef: option<ProfileSectionUi.listRef>=?,
  ~onScrolledDownChange,
  ~onPressTryAgain=?,
  ~renderHeader,
  ~renderEmptyState,
  ~testID=?,
  ~headerOffset=0.0,
  ~desktopFixedHeightOffset: option<float>=?,
) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let (isRefreshing, setIsRefreshing) = Bindings.ReactState.useBoolState(false)
  let {currentAccount} = StarterPackCardUi.useSession()
  let moderationOpts = PostUi.useModerationOpts()
  let editListsDialogControl = BadgeUi.useDialogControl()
  let (selectedProfile, setSelectedProfile) = Bindings.ProfileModeration.useEmptyProfileState()
  let {
    data,
    isFetching,
    isFetched,
    isError,
    error,
    refetch,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage,
  } = ListMembersQueries.useListMembersQuery(Nullable.make(list), None)
  let isEmpty =
    !isFetching &&
    !(
      switch data {
      | Nullable.Value(data) => data.pages->Array.some(page => page.items->Array.length > 0)
      | _ => false
      }
    )
  let isOwner = switch currentAccount {
  | Nullable.Value(account) =>
    Nullable.make(
      switch data {
      | Nullable.Value(data) =>
        let page = data.pages->Array.getUnsafe(0)
        page.list->RescriptAtproto.Graph.listCreator->RescriptAtproto.Graph.creatorDid ==
          account.did
      | _ => false
      },
    )
  | Null => Nullable.null
  | Undefined => Nullable.undefined
  }
  let items = React.useMemo5(() => {
    let items = []
    if isFetched {
      if isEmpty && isError {
        items->Array.push(errorItem)->ignore
      }
      if isEmpty {
        items->Array.push(emptyItem)->ignore
      } else {
        switch data {
        | Nullable.Value(data) =>
          data.pages->Array.forEach(page =>
            page.items->Array.forEach(
              listItem => items->Array.push(ListItem({listItem: listItem}))->ignore,
            )
          )
        | _ => ()
        }
      }
      if !isEmpty && isError {
        items->Array.push(loadMoreErrorItem)->ignore
      }
    } else if isFetching {
      items->Array.push(loadingItem)->ignore
    }
    items
  }, (isFetched, isEmpty, isError, data, isFetching))

  let onRefresh = React.useCallback2(
    () => ProfileListUi.refreshList(refetch, setIsRefreshing, "Failed to refresh lists"),
    (refetch, setIsRefreshing),
  )
  let onEndReached = React.useCallback4(
    () =>
      ProfileListUi.loadNextPage(
        fetchNextPage,
        isFetching || !hasNextPage || isError,
        "Failed to load more lists",
      ),
    (isFetching, hasNextPage, isError, fetchNextPage),
  )
  let onPressRetryLoadMore = React.useCallback1(() => fetchNextPage()->ignore, [fetchNextPage])
  let onPressEditMembership = React.useCallback1((e, profile) => {
    e->BadgeUi.preventDefault
    setSelectedProfile(profile)
    editListsDialogControl->BadgeUi.openDialog
  }, [editListsDialogControl])

  let renderItem = Bindings.ReactState.useCallback9(({ListMembersUi.item: item}) =>
    switch item {
    | Empty(_) => renderEmptyState()
    | Error(_) =>
      <ListMembersUi.ErrorMessage message={ProfileListUi.cleanError(error)} onPressTryAgain />
    | LoadMoreError(_) =>
      <ListMembersUi.LoadMoreRetryBtn
        label={l(Lingui.msgTag`There was an issue fetching the list. Tap here to try again.`)}
        onPress=onPressRetryLoadMore
      />
    | Loading(_) => <LoadingPlaceholder.ProfileCardFeed />
    | ListItem({listItem}) =>
      let profile = Bindings.ProfileModeration.listItemProfile(listItem)
      switch moderationOpts {
      | Nullable.Value(moderationOpts) =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.pyMd,
            RescriptUi.pxXl,
            RescriptUi.borderT,
            Style.Object(t.atoms.border_contrast_low),
          ])}
        >
          <ProfileCardUi.Link profile>
            <ProfileCardUi.Outer>
              <ProfileCardUi.Header>
                <ProfileCardUi.Avatar profile moderationOpts />
                <ProfileCardUi.NameAndHandle profile moderationOpts />
                {switch isOwner {
                | Nullable.Value(true) =>
                  <ListMembersUi.EditButton
                    testID={"user-" ++ Bindings.ProfileModeration.handle(profile) ++ "-editBtn"}
                    label={l(Lingui.msg({message: "Edit", context: "action"}))}
                    onPress={e => onPressEditMembership(e, profile)}
                    size=#small
                    color=#secondary
                  >
                    <ProfileListSectionUi.ButtonText>
                      {Lingui.trans(Lingui.msg({message: "Edit", context: "action"}))}
                    </ProfileListSectionUi.ButtonText>
                  </ListMembersUi.EditButton>
                | Value(false) => Bindings.ReactElements.falseNode
                | Null => React.null
                | Undefined => Bindings.ReactElements.undefined
                }}
              </ProfileCardUi.Header>
              <ProfileCardUi.Labels profile moderationOpts />
              <ProfileCardUi.Description profile />
            </ProfileCardUi.Outer>
          </ProfileCardUi.Link>
        </Bindings.NativeView>
      | _ => React.null
      }
    }
  , (
    renderEmptyState,
    error,
    onPressTryAgain,
    onPressRetryLoadMore,
    moderationOpts,
    isOwner,
    onPressEditMembership,
    l,
    t,
  ))
  let renderFooter = React.useCallback6(
    () =>
      isEmpty
        ? React.null
        : <Lists.Footer
            hasNextPage
            error={Nullable.make(ProfileListUi.cleanError(error))}
            isFetchingNextPage
            onRetry=fetchNextPage
            height={Nullable.make(180.0 + headerOffset)}
          />,
    (hasNextPage, error, isFetchingNextPage, fetchNextPage, isEmpty, headerOffset),
  )
  <Bindings.NativeView ?testID ?style>
    <ListMembersUi.List
      testID={testID->Option.flatMap(id => id == "" ? None : Some(id ++ "-flatlist"))}
      ref=scrollElRef
      data=items
      keyExtractor={item =>
        switch item {
        | ListItem({listItem}) =>
          listItem->RescriptAtproto.Graph.listItemSubject->RescriptAtproto.Graph.subjectDid
        | Empty({reactKey})
        | Error({reactKey})
        | Loading({reactKey})
        | LoadMoreError({reactKey}) => reactKey
        }}
      renderItem
      listHeaderComponent={isEmpty ? None : Some(renderHeader)}
      listFooterComponent=renderFooter
      refreshing=isRefreshing
      onRefresh={() => onRefresh()->ignore}
      headerOffset
      contentContainerStyle={{minHeight: Bindings.NativeDimensions.get("window").height * 1.5}}
      onScrolledDownChange
      onEndReached={() => onEndReached()->ignore}
      onEndReachedThreshold=0.6
      removeClippedSubviews=true
      desktopFixedHeight={switch desktopFixedHeightOffset {
      | Some(value) if Bindings.JsValue.isTruthy(value) => ListMembersUi.Number(value)
      | _ => ListMembersUi.Enabled(true)
      }}
    />
    <UserAddRemoveListsDialog control=editListsDialogControl profile=selectedProfile />
  </Bindings.NativeView>
}

let \"ListMembers" = make
