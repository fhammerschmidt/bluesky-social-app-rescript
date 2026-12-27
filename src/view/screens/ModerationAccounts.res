module Style = NativeStyle

type kind = Blocked | Muted
type infoProps = {style?: Style.t}
type phase = Empty | Failed(Nullable.t<unknown>) | Accounts(array<ProfileModeration.view>)

@module("#/lib/strings/errors") external cleanError: Nullable.t<unknown> => string = "cleanError"
type logPayload = {message: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logPayload) => unit = "error"

module ErrorScreen = {
  type props = {title: string, message: string, onPressTryAgain: unit => promise<unknown>}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

module List = {
  type props = {
    data: array<ProfileModeration.view>,
    keyExtractor: ProfileModeration.view => string,
    refreshing: bool,
    onRefresh: unit => promise<unit>,
    onEndReached: unit => promise<unit>,
    renderItem: NativeControls.FlatList.item<ProfileModeration.view> => React.element,
    initialNumToRender: int,
    @as("ListHeaderComponent") listHeaderComponent: React.component<infoProps>,
    @as("ListFooterComponent") listFooterComponent: React.element,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module Info = {
  @react.component
  let make = (~kind, ~style=?) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.wFull,
        Style.Object(theme.atoms.bg_contrast_25),
        RescriptUi.pyMd,
        RescriptUi.pxXl,
        RescriptUi.borderT,
        Style.Object(dict{"marginTop": JsValue.toUnknown(RescriptUi.borderWidth * -1.0)}),
        Style.Object(theme.atoms.border_contrast_low),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textCenter,
          RescriptUi.textSm,
          Style.Object(theme.atoms.text_contrast_high),
        ])}
      >
        {switch kind {
        | Blocked =>
          Lingui.trans(
            Lingui.msgTag`Blocked accounts cannot reply in your threads, mention you, or otherwise interact with you. You will not see their content and they will be prevented from seeing yours.`,
          )
        | Muted =>
          Lingui.trans(
            Lingui.msgTag`Muted accounts have their posts removed from your feed and from your notifications. Mutes are completely private.`,
          )
        }}
      </RescriptUi.Text>
    </NativeView.Styled>
  }
}

module BlockedInfo = {
  @react.componentWithProps
  let make = ({?style}: infoProps) => <Info kind=Blocked ?style />
}

module MutedInfo = {
  @react.componentWithProps
  let make = ({?style}: infoProps) => <Info kind=Muted ?style />
}

module EmptyState = {
  @react.component
  let make = (~kind) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled
      style={Style.Array([RescriptUi.pt2xl, RescriptUi.pxXl, RescriptUi.alignCenter])}
    >
      <NativeView.Styled
        style={Style.Array([
          RescriptUi.pyMd,
          RescriptUi.pxLg,
          RescriptUi.roundedSm,
          Style.Object(theme.atoms.bg_contrast_25),
          RescriptUi.border,
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}),
        ])}
      >
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.textCenter,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {switch kind {
          | Blocked =>
            Lingui.trans(
              Lingui.msgTag`You have not blocked any accounts yet. To block an account, go to their profile and select "Block account" from the menu on their account.`,
            )
          | Muted =>
            Lingui.trans(
              Lingui.msgTag`You have not muted any accounts yet. To mute an account, go to their profile and select "Mute account" from the menu on their account.`,
            )
          }}
        </RescriptUi.Text>
      </NativeView.Styled>
    </NativeView.Styled>
  }
}

let useAccountScreen = (
  kind,
  useQuery: unit => ReactQuery.infiniteQueryResult<'page>,
  getProfiles: 'page => array<ProfileModeration.view>,
) => {
  let theme = RescriptUi.useTheme()
  let moderationOpts = ModerationOptions.useModerationOpts()
  let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
  let {
    data,
    isFetching,
    isError,
    error,
    refetch,
    hasNextPage,
    fetchNextPage,
    isFetchingNextPage,
  } = useQuery()
  let dataOption = data->Nullable.toOption
  let isEmpty =
    !isFetching &&
    !(
      dataOption->Option.mapOr(false, data =>
        data.pages->Array.some(page => getProfiles(page)->Array.length > 0)
      )
    )
  let profiles = React.useMemo1(
    () => dataOption->Option.mapOr([], data => data.pages->Array.flatMap(getProfiles)),
    [data],
  )
  let phase = if isEmpty {
    if isError {
      Failed(error)
    } else {
      Empty
    }
  } else {
    Accounts(profiles)
  }
  let onRefresh = React.useMemo2(() =>
    NativeControl.createPreparedAwaitRecovery(
      () => setIsPTRing(true),
      _ => None,
      (_, _) => (),
      _ => refetch(),
      (_, _) => setIsPTRing(false),
      (_, reason) => {
        logError("Failed to refresh my muted accounts", {message: reason})
        setIsPTRing(false)
      },
    )
  , (refetch, setIsPTRing))
  let onEndReached = React.useMemo4(() =>
    NativeControl.createSelectedAwaitGuard(_ =>
      if isFetching || !hasNextPage || isError {
        None
      } else {
        Some({
          NativeControl.start: fetchNextPage,
          onSuccess: () => (),
          onFailure: reason =>
            logError("Failed to load more of my muted accounts", {message: reason}),
        })
      }
    )
  , (isFetching, hasNextPage, isError, fetchNextPage))
  let renderItem = ({item, index}: NativeControls.FlatList.item<ProfileModeration.view>) =>
    switch moderationOpts {
    | None => React.null
    | Some(moderationOpts) =>
      <NativeView.Styled
        style={Style.Array([
          RescriptUi.pyMd,
          RescriptUi.pxXl,
          RescriptUi.borderT,
          Style.Object(theme.atoms.border_contrast_low),
        ])}
        key={ProfileModeration.did(item)}
      >
        {switch kind {
        | Blocked =>
          <ProfileCardMain.DefaultView
            testID={`blockedAccount-${Int.toString(index)}`} profile=item moderationOpts
          />
        | Muted =>
          <ProfileCardMain.LinkView
            profile=item
            testID={`mutedAccount-${Int.toString(index)}`}
            children={ReactElements.RenderChild.node(
              <ProfileCardMain.OuterView>
                <ProfileCardMain.HeaderView>
                  <ProfileCardMain.AvatarView profile=item moderationOpts />
                  <ProfileCardMain.NameAndHandleView profile=item moderationOpts />
                </ProfileCardMain.HeaderView>
                <ProfileCardMain.LabelsView profile=item moderationOpts />
                <ProfileCardMain.DescriptionView profile=item />
              </ProfileCardMain.OuterView>,
            )}
          />
        }}
      </NativeView.Styled>
    }
  let (testID, info) = switch kind {
  | Blocked => ("blockedAccountsScreen", BlockedInfo.make)
  | Muted => ("mutedAccountsScreen", MutedInfo.make)
  }
  <LayoutHeaderUi.Screen testID>
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>
          {switch kind {
          | Blocked => Lingui.trans(Lingui.msgTag`Blocked Accounts`)
          | Muted => Lingui.trans(Lingui.msgTag`Muted Accounts`)
          }}
        </LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot />
    </LayoutHeaderUi.Outer>
    {switch phase {
    | Empty | Failed(_) =>
      <LayoutHeaderUi.Center>
        <Info kind style={Style.Array([RescriptUi.borderB])} />
        {switch phase {
        | Failed(error) =>
          <ErrorScreen title="Oops!" message={cleanError(error)} onPressTryAgain=refetch />
        | _ => <EmptyState kind />
        }}
      </LayoutHeaderUi.Center>
    | Accounts(profiles) =>
      <List
        data=profiles
        keyExtractor=ProfileModeration.did
        refreshing=isPTRing
        onRefresh
        onEndReached
        renderItem
        initialNumToRender=15
        listHeaderComponent=info
        listFooterComponent={<Lists.Footer
          isFetchingNextPage
          hasNextPage
          error={Nullable.make(cleanError(error))}
          onRetry=fetchNextPage
        />}
      />
    }}
  </LayoutHeaderUi.Screen>
}

module BlockedScreen = {
  @react.component
  let make = () =>
    useAccountScreen(Blocked, MyBlockedAccounts.useMyBlockedAccountsQuery, (
      page: MyBlockedAccounts.page,
    ) => page.blocks)
}

module MutedScreen = {
  @react.component
  let make = () =>
    useAccountScreen(Muted, MyMutedAccounts.useMyMutedAccountsQuery, (page: MyMutedAccounts.page) =>
      page.mutes
    )
}

let \"ModerationBlockedAccounts" = BlockedScreen.make
let \"ModerationMutedAccounts" = MutedScreen.make
