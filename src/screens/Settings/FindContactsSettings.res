module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Query = Bindings.ReactQuery
module Profile = Bindings.ProfileModeration
module Client = RescriptAtproto.Client

let isFollowing = profile =>
  switch Profile.viewer(profile) {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.following)
  | _ => false
  }

let followError = (l, err) => {
  if AccountSecurityUi.isNetworkError(err) {
    FindContactsSettingsUi.showError(
      l(Lingui.msgTag`Could not follow all matches - please check your network connection.`),
      {kind: #error},
    )
  } else {
    AccountSecurityUi.logError("Failed to follow all matches", {safeMessage: err})
    FindContactsSettingsUi.showError(
      l(
        Lingui.msgTag`Could not follow all matches. ${Lingui.Text(
          AccountSecurityUi.cleanError(err),
        )}`,
      ),
      {kind: #error},
    )
  }
}

module Intro = {
  type props = {}

  let make = React.component((_props: props) => {
    let gutter = InterestsSettingsUi.useGutters([#base])
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let inviteFriendsControl = BadgeUi.useDialogControl()
    let {data: isAvailable, isSuccess} = Query.useQuery({
      queryKey: ["contacts-available"],
      queryFn: async () => await Bindings.ExpoContacts.isAvailableAsync(),
    })
    <FindContactsSettingsUi.Content contentContainerStyle={Style.Array([gutter, RescriptUi.gapLg])}>
      <HeroImage />
      <RescriptUi.Text style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold])}>
        {Lingui.trans(Lingui.msgTag`Find people you know`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.transWithComponents(
          Lingui.msgTag`Find your friends on Bluesky by verifying your phone number and matching with your contacts. We protect your information and you control what happens next. <0>Learn more</0>`,
          dict{
            "0": <ModerationDialogUi.InlineLinkText
              to=FindContactsSettingsUi.announcement
              label={l(
                Lingui.msg({
                  message: "Learn more about importing contacts",
                  context: "english-only-resource",
                }),
              )}
              style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
            />,
          },
        )}
      </RescriptUi.Text>
      {Bindings.JsValue.isTruthy(isAvailable)
        ? <FindContactsSettingsUi.Link
            to={{screen: #FindContactsFlow}}
            label={l(Lingui.msgTag`Import contacts`)}
            size=#large
            color=#primary
            style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter])}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Import contacts`)}</BadgeUi.ButtonText>
          </FindContactsSettingsUi.Link>
        : isSuccess
        ? <AppPasswordUi.ErrorAdmonition kind=#error>
          {Lingui.trans(
            Lingui.msgTag`Contact sync is not available on this device, as the app is unable to access your contacts.`,
          )}
        </AppPasswordUi.ErrorAdmonition>
        : Bindings.ReactElements.falseNode}
      <FindContactsSettingsUi.Button
        label={l(Lingui.msgTag`Share my profile`)}
        size=#large
        color=#secondary
        onPress={() => {
          PostUi.metric(
            ax,
            "invite:dialog:open",
            dict{"logContext": Bindings.JsValue.toUnknown("FindContactsSettings")},
          )
          BadgeUi.openDialog(inviteFriendsControl)
        }}
        style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter])}
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Share my profile`)}</BadgeUi.ButtonText>
      </FindContactsSettingsUi.Button>
      <InviteFriendsDialog control=inviteFriendsControl />
    </FindContactsSettingsUi.Content>
  })
}

module MatchItem = {
  type props = {
    profile: Profile.view,
    isFirst: bool,
    isLast: bool,
    moderationOpts: Profile.options,
    dismissMatch: string => unit,
  }

  let make = React.component(({profile, isFirst, isLast, moderationOpts, dismissMatch}: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let shadow = ProfileCardUi.useProfileShadow(profile)
    let radius = Bindings.JsValue.toUnknown(FindContactsSettingsUi.borderRadiusLg)
    <Bindings.NativeView style={Style.Array([RescriptUi.pxXl])}>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.pMd,
          RescriptUi.borderT,
          FindContactsSettingsUi.borderX,
          Style.Object(RescriptUi.borderContrastHigh(t.atoms)),
          isFirst
            ? Style.Array([
                RescriptUi.curveContinuous,
                Style.Object(dict{"borderTopLeftRadius": radius}),
                Style.Object(dict{"borderTopRightRadius": radius}),
              ])
            : Style.False,
          isLast
            ? Style.Array([
                RescriptUi.borderB,
                RescriptUi.curveContinuous,
                Style.Object(dict{"borderBottomLeftRadius": radius}),
                Style.Object(dict{"borderBottomRightRadius": radius}),
                RescriptUi.mbSm,
              ])
            : Style.False,
        ])}
      >
        <ProfileCardUi.Header>
          <ProfileCardUi.Avatar profile moderationOpts />
          <ProfileCardUi.NameAndHandle profile moderationOpts />
          <FindContactsSettingsUi.FollowButton
            profile
            moderationOpts
            logContext=#FindContacts
            onFollow={() => PostUi.metric(ax, "contacts:settings:follow", dict{})}
          />
          {!isFollowing(shadow)
            ? <FindContactsSettingsUi.Button
                color=#secondary
                variant=#ghost
                label={l(Lingui.msgTag`Remove suggestion`)}
                onPress={() => dismissMatch(Profile.did(profile))}
                hoverStyle={Style.Array([
                  RescriptUi.bgTransparent,
                  Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}),
                ])}
                hitSlop={FindContactsSettingsUi.Button.Pixels(8.)}
              >
                <ModerationDialogUi.ButtonIcon
                  icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"
                />
              </FindContactsSettingsUi.Button>
            : Bindings.ReactElements.falseNode}
        </ProfileCardUi.Header>
      </Bindings.NativeView>
    </Bindings.NativeView>
  })
}

module StatusHeader = {
  type props = {numMatches: int, isPending: bool, isAnyUnfollowed: bool}

  let make = React.component(({numMatches, isPending, isAnyUnfollowed}: props) => {
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let pdsClient = ListQueryContext.usePdsClient()
    let client = ListQueryContext.useAppviewClient()
    let queryClient = Query.useQueryClient()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let {
      mutate: onFollowAll,
      isPending: isFollowingAll,
      isSuccess: hasFollowedAll,
    } = Query.useActionWithSuccessAndError({
      mutationFn: async () => {
        let didsToFollow = []
        let cursor = ref(None)
        while true {
          let page = await Client.call(
            client,
            FindContactsQueries.getMatches,
            {limit: 100, cursor: cursor.contents},
          )
          cursor := page.cursor
          for profile of page.matches {
            let did = Profile.did(profile)
            if (
              Some(did) != currentAccount->Option.map(account => account.did) &&
              !BlockedAndMuted.isBlockedOrBlocking(profile) &&
              !Bindings.JsValue.isTruthy(BlockedAndMuted.isMuted(profile)) &&
              !isFollowing(profile)
            ) {
              didsToFollow->Array.push(did)->ignore
            }
          }
          if !Bindings.JsValue.isTruthy(cursor.contents) {
            break
          }
        }
        PostUi.metric(
          ax,
          "contacts:settings:followAll",
          dict{"followCount": Bindings.JsValue.toUnknown(didsToFollow->Array.length)},
        )
        let uris = await Wait.wait(
          500.,
          FindContactsSettingsUi.bulkWriteFollows(pdsClient, client, didsToFollow),
        )
        for did of didsToFollow {
          FindContactsSettingsUi.updateProfileShadow(
            queryClient,
            did,
            {followingUri: uris->Map.get(did)},
          )
        }
      },
      onSuccess: _ =>
        AccountSecurityUi.showSuccess(l(Lingui.msgTag`Followed all matches`), {kind: #success}),
      onError: err => followError(l, err),
    })
    if !(numMatches > 0) {
      React.null
    } else if isPending {
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          FindContactsSettingsUi.py3xl,
          RescriptUi.alignCenter,
        ])}
      >
        <SettingsActivityUi.Loader size=#xl />
      </Bindings.NativeView>
    } else {
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.ptXl,
          RescriptUi.pxXl,
          RescriptUi.pbMd,
          RescriptUi.flexRow,
          RescriptUi.justifyBetween,
          RescriptUi.alignCenter,
        ])}
      >
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
          {Lingui.trans(
            Lingui.msg({
              message: Lingui.pluralText(
                numMatches :> float,
                {one: "# contact found", other: "# contacts found"},
              ),
            }),
          )}
        </RescriptUi.Text>
        {isAnyUnfollowed
          ? <FindContactsSettingsUi.Button
              label={l(Lingui.msgTag`Follow all`)}
              color=#primary
              size=#small
              variant=#ghost
              onPress={() => onFollowAll()}
              disabled={isFollowingAll || hasFollowedAll}
              hitSlop={FindContactsSettingsUi.Button.Insets(FindContactsSettingsUi.hitSlop10)}
              style={Style.Array([RescriptUi.px0, RescriptUi.py0, FindContactsSettingsUi.rounded0])}
              hoverStyle={Style.Array([
                RescriptUi.bgTransparent,
                Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}),
              ])}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Follow all`)}</BadgeUi.ButtonText>
            </FindContactsSettingsUi.Button>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    }
  })
}

module StatusFooter = {
  type props = {syncedAt: string}

  let make = React.component(({syncedAt}: props) => {
    let {translate: l, i18n} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let ax = PostUi.useAnalytics()
    let client = ListQueryContext.useAppviewClient()
    let queryClient = Query.useQueryClient()
    let {mutate: removeData, isPending} = Query.useActionMutation({
      mutationFn: async () => {
        await Client.call(client, FindContactsSettingsUi.removeDataMethod, dict{})
        ()
      },
      onMutate: () => PostUi.metric(ax, "contacts:settings:removeData", dict{}),
      onSuccess: _ => {
        FindContactsSettingsUi.showToast(l(Lingui.msgTag`Contacts removed`))
        Query.setQueryData(
          queryClient,
          FindContactsQueries.findContactsStatusQueryKey,
          ({syncStatus: Nullable.Undefined}: FindContactsQueries.status),
        )->ignore
      },
      onError: err =>
        if AccountSecurityUi.isNetworkError(err) {
          FindContactsSettingsUi.showError(
            l(
              Lingui.msgTag`Failed to remove data due to a network error, please check your internet connection.`,
            ),
            {kind: #error},
          )
        } else {
          AccountSecurityUi.logError("Remove data failed", {safeMessage: err})
          FindContactsSettingsUi.showError(
            l(
              Lingui.msgTag`Failed to remove data. ${Lingui.Text(
                AccountSecurityUi.cleanError(err),
              )}`,
            ),
            {kind: #error},
          )
        },
    })
    <Bindings.NativeView style={Style.Array([RescriptUi.pxXl, RescriptUi.pyXl, RescriptUi.gap4xl])}>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXs, RescriptUi.alignStart])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Contacts imported`)}
        </RescriptUi.Text>
        <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`We will notify you when we find your friends.`)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Imported on ${Lingui.Text(
                Lingui.dateWithOptions(i18n, Date.fromString(syncedAt), {dateStyle: #long}),
              )}`,
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <FindContactsSettingsUi.Link
          label={l(Lingui.msgTag`Resync contacts`)}
          to={{screen: #FindContactsFlow}}
          onPress={() => {
            let daysSinceLastSync = Math.floor(
              (Date.now() - Date.getTime(Date.fromString(syncedAt))) / 86400000.,
            )
            PostUi.metric(
              ax,
              "contacts:settings:resync",
              dict{"daysSinceLastSync": Bindings.JsValue.toUnknown(daysSinceLastSync)},
            )
          }}
          size=#small
          color=#primary_subtle
          style={Style.Array([RescriptUi.mtXs])}
        >
          <ModerationDialogUi.ButtonIcon
            icon=SvgIconArrowRotate.\"ArrowRotateClockwise_Stroke2_Corner0_Rounded"
          />
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Resync contacts`)}</BadgeUi.ButtonText>
        </FindContactsSettingsUi.Link>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXs, RescriptUi.alignStart])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Delete contacts`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`Bluesky stores your contacts as encoded data. Removing your contacts will immediately delete this data.`,
          )}
        </RescriptUi.Text>
        <FindContactsSettingsUi.Button
          label={l(Lingui.msgTag`Remove all contacts`)}
          onPress={() => removeData()}
          size=#small
          color=#negative_subtle
          disabled=isPending
          style={Style.Array([RescriptUi.mtXs])}
        >
          <ModerationDialogUi.ButtonIcon
            icon={isPending
              ? AccountDataDialogsUi.loaderIcon
              : SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"}
          />
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Remove all contacts`)}
          </BadgeUi.ButtonText>
        </FindContactsSettingsUi.Button>
      </Bindings.NativeView>
    </Bindings.NativeView>
  })
}

module SyncStatus = {
  type props = {info: FindContactsQueries.syncStatus, refetchStatus: unit => promise<unknown>}

  let make = React.component(({info, refetchStatus}: props) => {
    let ax = PostUi.useAnalytics()
    let client = ListQueryContext.useAppviewClient()
    let queryClient = Query.useQueryClient()
    let {translate: l} = Lingui.useLingui()
    let moderationOpts = ListQueryContext.useModerationOpts()
    let {
      data,
      isPending,
      hasNextPage,
      fetchNextPage,
      isFetchingNextPage,
      refetch: refetchMatches,
    } = FindContactsQueries.useContactsMatchesQuery()
    let (isPTR, setIsPTR) = Bindings.ReactState.useBoolState(false)
    let onRefresh = () => {
      setIsPTR(true)
      Promise.all([refetchStatus(), refetchMatches()])
      ->Bindings.JsPromise.finallyDo(() => setIsPTR(false))
      ->ignore
    }
    let {mutate: dismissMatch} = Query.useOptimisticErrorMutation({
      mutationFn: async did => {
        await Client.call(client, FindContactsSettingsUi.dismissMatchMethod, {subject: did})
        ()
      },
      onMutate: async did => {
        PostUi.metric(ax, "contacts:settings:dismiss", dict{})
        FindContactsQueries.optimisticRemoveMatch(queryClient, did)
      },
      onError: err => {
        refetchMatches()->ignore
        followError(l, err)
      },
    })
    let profiles = switch data {
    | Nullable.Value(data) =>
      data
      ->Query.optionalInfinitePages
      ->Option.map(pages => pages->Array.flatMap(page => page.matches))
      ->Option.getOr([])
    | _ => []
    }
    let numProfiles = profiles->Array.length
    let isAnyUnfollowed = profiles->Array.some(profile => !isFollowing(profile))
    let renderItem = React.useCallback3(
      ({item, index}: Bindings.NativeControls.FlatList.item<Profile.view>) =>
        switch moderationOpts {
        | Nullable.Value(moderationOpts) =>
          <MatchItem
            profile=item
            isFirst={index == 0}
            isLast={index == numProfiles - 1}
            moderationOpts
            dismissMatch
          />
        | _ => React.null
        },
      (numProfiles, moderationOpts, dismissMatch),
    )
    let onEndReached = () =>
      if hasNextPage && !isFetchingNextPage {
        fetchNextPage()->ignore
      }
    <FindContactsSettingsUi.List
      data=profiles
      renderItem
      listHeaderComponent={<StatusHeader numMatches=info.matchesCount isPending isAnyUnfollowed />}
      listFooterComponent={<StatusFooter syncedAt=info.syncedAt />}
      onRefresh
      refreshing=isPTR
      onEndReached
    />
  })
}

type props = {key?: string}

let \"FindContactsSettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let statusQuery = FindContactsQueries.useContactsSyncStatusQuery()
  let data = Query.fullNullableData(statusQuery)
  let error = Query.fullRawReason(statusQuery)
  let refetch = Query.fullRefetch(statusQuery)
  let isFocused = Bindings.ReactNavigation.useIsFocused()
  let logPresented = React.useEffectEvent(() => {
    let status = data->Nullable.toOption->Option.flatMap(d => d.syncStatus->Nullable.toOption)
    PostUi.metric(
      ax,
      "contacts:settings:presented",
      dict{
        "hasPreviouslySynced": Bindings.JsValue.toUnknown(Bindings.JsValue.isTruthy(status)),
        "matchCount": Bindings.JsValue.toUnknown(status->Option.map(s => s.matchesCount)),
      },
    )
  })
  React.useEffect2(() => {
    if Bindings.JsValue.isTruthy(data) && isFocused {
      logPresented()
    }
    None
  }, (data, isFocused))
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msgTag`Find and invite friends`)}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    {ContactDiscoveryUi.isNative
      ? switch data {
        | Nullable.Value(data) if Bindings.JsValue.isTruthy(data) =>
          switch data.syncStatus->Nullable.toOption {
          | Some(info) if Bindings.JsValue.isTruthy(info) =>
            <SyncStatus info refetchStatus=refetch />
          | _ => <Intro />
          }
        | _ if Bindings.JsValue.isTruthy(error) =>
          <FindContactsSettingsUi.ErrorScreen
            title={l(Lingui.msgTag`Error getting the latest data.`)}
            message={AccountSecurityUi.cleanError(error)}
            onPressTryAgain=refetch
          />
        | _ =>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.justifyCenter,
              RescriptUi.alignCenter,
            ])}
          >
            <SettingsActivityUi.Loader size=#xl />
          </Bindings.NativeView>
        }
      : <FindContactsSettingsUi.ErrorScreen
          title={l(Lingui.msgTag`Not available on this platform.`)}
          message={l(Lingui.msgTag`Please use the native app to import your contacts.`)}
        />}
  </SettingsScreenUi.Screen>
})

let make = \"FindContactsSettingsScreen"
