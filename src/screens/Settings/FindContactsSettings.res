module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module U = RescriptUi
module Ui = FindContactsSettingsUi
module Q = Bindings.ReactQuery
module Profile = Bindings.ProfileModeration
module Client = RescriptAtproto.Client
module Analytics = PostUi

let isFollowing = profile =>
  switch Profile.viewer(profile) {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.following)
  | _ => false
  }

let followError = (l, err) => {
  if AccountSecurityUi.isNetworkError(err) {
    Ui.showError(
      l(Lingui.msgTag`Could not follow all matches - please check your network connection.`),
      {kind: #error},
    )
  } else {
    AccountSecurityUi.logError("Failed to follow all matches", {safeMessage: err})
    Ui.showError(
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
    let t = U.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = Analytics.useAnalytics()
    let inviteFriendsControl = BadgeUi.useDialogControl()
    let {data: isAvailable, isSuccess} = Q.useQuery({
      queryKey: ["contacts-available"],
      queryFn: async () => await Bindings.ExpoContacts.isAvailableAsync(),
    })
    <Ui.Content contentContainerStyle={Style.Array([gutter, U.gapLg])}>
      <HeroImage />
      <U.Text style={Style.Array([U.textXl, U.fontBold])}>
        {Lingui.trans(Lingui.msgTag`Find people you know`)}
      </U.Text>
      <U.Text
        style={Style.Array([U.textMd, U.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
      >
        {Lingui.transWithComponents(
          Lingui.msgTag`Find your friends on Bluesky by verifying your phone number and matching with your contacts. We protect your information and you control what happens next. <0>Learn more</0>`,
          dict{
            "0": <ModerationDialogUi.InlineLinkText
              to=Ui.announcement
              label={l(
                Lingui.msg({
                  message: "Learn more about importing contacts",
                  context: "english-only-resource",
                }),
              )}
              style={Style.Array([U.textMd, U.leadingSnug])}
            />,
          },
        )}
      </U.Text>
      {Bindings.JsValue.isTruthy(isAvailable)
        ? <Ui.Link
            to={{screen: #FindContactsFlow}}
            label={l(Lingui.msgTag`Import contacts`)}
            size=#large
            color=#primary
            style={Style.Array([U.flex1, U.justifyCenter])}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Import contacts`)}</BadgeUi.ButtonText>
          </Ui.Link>
        : isSuccess
        ? <AppPasswordUi.ErrorAdmonition kind=#error>
          {Lingui.trans(
            Lingui.msgTag`Contact sync is not available on this device, as the app is unable to access your contacts.`,
          )}
        </AppPasswordUi.ErrorAdmonition>
        : Bindings.ReactElements.falseNode}
      <Ui.Button
        label={l(Lingui.msgTag`Share my profile`)}
        size=#large
        color=#secondary
        onPress={() => {
          Analytics.metric(
            ax,
            "invite:dialog:open",
            dict{"logContext": Bindings.JsValue.toUnknown("FindContactsSettings")},
          )
          BadgeUi.openDialog(inviteFriendsControl)
        }}
        style={Style.Array([U.flex1, U.justifyCenter])}
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Share my profile`)}</BadgeUi.ButtonText>
      </Ui.Button>
      <InviteFriendsDialog control=inviteFriendsControl />
    </Ui.Content>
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
    let t = U.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = Analytics.useAnalytics()
    let shadow = ProfileCardUi.useProfileShadow(profile)
    let radius = Bindings.JsValue.toUnknown(Ui.borderRadiusLg)
    <Bindings.NativeView style={Style.Array([U.pxXl])}>
      <Bindings.NativeView
        style={Style.Array([
          U.pMd,
          U.borderT,
          Ui.borderX,
          Style.Object(U.borderContrastHigh(t.atoms)),
          isFirst
            ? Style.Array([
                U.curveContinuous,
                Style.Object(dict{"borderTopLeftRadius": radius}),
                Style.Object(dict{"borderTopRightRadius": radius}),
              ])
            : Style.False,
          isLast
            ? Style.Array([
                U.borderB,
                U.curveContinuous,
                Style.Object(dict{"borderBottomLeftRadius": radius}),
                Style.Object(dict{"borderBottomRightRadius": radius}),
                U.mbSm,
              ])
            : Style.False,
        ])}
      >
        <ProfileCardUi.Header>
          <ProfileCardUi.Avatar profile moderationOpts />
          <ProfileCardUi.NameAndHandle profile moderationOpts />
          <Ui.FollowButton
            profile
            moderationOpts
            logContext=#FindContacts
            onFollow={() => Analytics.metric(ax, "contacts:settings:follow", dict{})}
          />
          {!isFollowing(shadow)
            ? <Ui.Button
                color=#secondary
                variant=#ghost
                label={l(Lingui.msgTag`Remove suggestion`)}
                onPress={() => dismissMatch(Profile.did(profile))}
                hoverStyle={Style.Array([
                  U.bgTransparent,
                  Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}),
                ])}
                hitSlop={Ui.Button.Pixels(8.)}
              >
                <ModerationDialogUi.ButtonIcon
                  icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"
                />
              </Ui.Button>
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
    let ax = Analytics.useAnalytics()
    let pdsClient = ListQueryContext.usePdsClient()
    let client = ListQueryContext.useAppviewClient()
    let queryClient = Q.useQueryClient()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let {
      mutate: onFollowAll,
      isPending: isFollowingAll,
      isSuccess: hasFollowedAll,
    } = Q.useActionWithSuccessAndError({
      mutationFn: async () => {
        let didsToFollow = []
        let cursor = ref(None)
        while true {
          let page = await Client.call(
            client,
            Ui.getMatchesMethod,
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
        Analytics.metric(
          ax,
          "contacts:settings:followAll",
          dict{"followCount": Bindings.JsValue.toUnknown(didsToFollow->Array.length)},
        )
        let uris = await Wait.wait(500., Ui.bulkWriteFollows(pdsClient, client, didsToFollow))
        for did of didsToFollow {
          Ui.updateProfileShadow(queryClient, did, {followingUri: uris->Map.get(did)})
        }
      },
      onSuccess: _ =>
        AccountSecurityUi.showSuccess(l(Lingui.msgTag`Followed all matches`), {kind: #success}),
      onError: err => followError(l, err),
    })
    if !(numMatches > 0) {
      React.null
    } else if isPending {
      <Bindings.NativeView style={Style.Array([U.wFull, Ui.py3xl, U.alignCenter])}>
        <SettingsActivityUi.Loader size=#xl />
      </Bindings.NativeView>
    } else {
      <Bindings.NativeView
        style={Style.Array([U.ptXl, U.pxXl, U.pbMd, U.flexRow, U.justifyBetween, U.alignCenter])}
      >
        <U.Text style={Style.Array([U.textMd, U.fontSemiBold])}>
          {Lingui.trans(
            Lingui.msg({
              message: Lingui.pluralText(
                numMatches :> float,
                {one: "# contact found", other: "# contacts found"},
              ),
            }),
          )}
        </U.Text>
        {isAnyUnfollowed
          ? <Ui.Button
              label={l(Lingui.msgTag`Follow all`)}
              color=#primary
              size=#small
              variant=#ghost
              onPress={() => onFollowAll()}
              disabled={isFollowingAll || hasFollowedAll}
              hitSlop={Ui.Button.Insets(Ui.hitSlop10)}
              style={Style.Array([U.px0, U.py0, Ui.rounded0])}
              hoverStyle={Style.Array([
                U.bgTransparent,
                Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}),
              ])}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Follow all`)}</BadgeUi.ButtonText>
            </Ui.Button>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    }
  })
}

module StatusFooter = {
  type props = {syncedAt: string}

  let make = React.component(({syncedAt}: props) => {
    let {translate: l, i18n} = Lingui.useLingui()
    let t = U.useTheme()
    let ax = Analytics.useAnalytics()
    let client = ListQueryContext.useAppviewClient()
    let queryClient = Q.useQueryClient()
    let {mutate: removeData, isPending} = Q.useActionMutation({
      mutationFn: async () => {
        await Client.call(client, Ui.removeDataMethod, dict{})
        ()
      },
      onMutate: () => Analytics.metric(ax, "contacts:settings:removeData", dict{}),
      onSuccess: _ => {
        Ui.showToast(l(Lingui.msgTag`Contacts removed`))
        Q.setQueryData(
          queryClient,
          Ui.findContactsStatusQueryKey,
          ({syncStatus: Nullable.Undefined}: Ui.status),
        )->ignore
      },
      onError: err =>
        if AccountSecurityUi.isNetworkError(err) {
          Ui.showError(
            l(
              Lingui.msgTag`Failed to remove data due to a network error, please check your internet connection.`,
            ),
            {kind: #error},
          )
        } else {
          AccountSecurityUi.logError("Remove data failed", {safeMessage: err})
          Ui.showError(
            l(
              Lingui.msgTag`Failed to remove data. ${Lingui.Text(
                AccountSecurityUi.cleanError(err),
              )}`,
            ),
            {kind: #error},
          )
        },
    })
    <Bindings.NativeView style={Style.Array([U.pxXl, U.pyXl, U.gap4xl])}>
      <Bindings.NativeView style={Style.Array([U.gapXs, U.alignStart])}>
        <U.Text style={Style.Array([U.textMd, U.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Contacts imported`)}
        </U.Text>
        <Bindings.NativeView style={Style.Array([U.gap2xs])}>
          <U.Text
            style={Style.Array([
              U.textSm,
              U.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`We will notify you when we find your friends.`)}
          </U.Text>
          <U.Text
            style={Style.Array([
              U.textSm,
              U.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Imported on ${Lingui.Text(
                Lingui.dateWithOptions(i18n, Date.fromString(syncedAt), {dateStyle: #long}),
              )}`,
            )}
          </U.Text>
        </Bindings.NativeView>
        <Ui.Link
          label={l(Lingui.msgTag`Resync contacts`)}
          to={{screen: #FindContactsFlow}}
          onPress={() => {
            let daysSinceLastSync = Math.floor(
              (Date.now() - Date.getTime(Date.fromString(syncedAt))) / 86400000.,
            )
            Analytics.metric(
              ax,
              "contacts:settings:resync",
              dict{"daysSinceLastSync": Bindings.JsValue.toUnknown(daysSinceLastSync)},
            )
          }}
          size=#small
          color=#primary_subtle
          style={Style.Array([U.mtXs])}
        >
          <ModerationDialogUi.ButtonIcon
            icon=SvgIconArrowRotate.\"ArrowRotateClockwise_Stroke2_Corner0_Rounded"
          />
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Resync contacts`)}</BadgeUi.ButtonText>
        </Ui.Link>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([U.gapXs, U.alignStart])}>
        <U.Text style={Style.Array([U.textMd, U.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Delete contacts`)}
        </U.Text>
        <U.Text
          style={Style.Array([U.textSm, U.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
        >
          {Lingui.trans(
            Lingui.msgTag`Bluesky stores your contacts as encoded data. Removing your contacts will immediately delete this data.`,
          )}
        </U.Text>
        <Ui.Button
          label={l(Lingui.msgTag`Remove all contacts`)}
          onPress={() => removeData()}
          size=#small
          color=#negative_subtle
          disabled=isPending
          style={Style.Array([U.mtXs])}
        >
          <ModerationDialogUi.ButtonIcon
            icon={isPending
              ? AccountDataDialogsUi.loaderIcon
              : SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"}
          />
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Remove all contacts`)}
          </BadgeUi.ButtonText>
        </Ui.Button>
      </Bindings.NativeView>
    </Bindings.NativeView>
  })
}

module SyncStatus = {
  type props = {info: Ui.syncStatus, refetchStatus: unit => promise<unknown>}

  let make = React.component(({info, refetchStatus}: props) => {
    let ax = Analytics.useAnalytics()
    let client = ListQueryContext.useAppviewClient()
    let queryClient = Q.useQueryClient()
    let {translate: l} = Lingui.useLingui()
    let moderationOpts = ListQueryContext.useModerationOpts()
    let {
      data,
      isPending,
      hasNextPage,
      fetchNextPage,
      isFetchingNextPage,
      refetch: refetchMatches,
    } = Ui.useContactsMatchesQuery()
    let (isPTR, setIsPTR) = Bindings.ReactState.useBoolState(false)
    let onRefresh = () => {
      setIsPTR(true)
      Promise.all([refetchStatus(), refetchMatches()])
      ->Bindings.JsPromise.finallyDo(() => setIsPTR(false))
      ->ignore
    }
    let {mutate: dismissMatch} = Q.useOptimisticErrorMutation({
      mutationFn: async did => {
        await Client.call(client, Ui.dismissMatchMethod, {subject: did})
        ()
      },
      onMutate: async did => {
        Analytics.metric(ax, "contacts:settings:dismiss", dict{})
        Ui.optimisticRemoveMatch(queryClient, did)
      },
      onError: err => {
        refetchMatches()->ignore
        followError(l, err)
      },
    })
    let profiles = switch data {
    | Nullable.Value(data) =>
      data
      ->Q.optionalInfinitePages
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
    <Ui.List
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
  let ax = Analytics.useAnalytics()
  let {data, error, refetch} = Ui.useContactsSyncStatusQuery()
  let isFocused = Bindings.ReactNavigation.useIsFocused()
  let logPresented = React.useEffectEvent(() => {
    let status = data->Nullable.toOption->Option.flatMap(d => d.syncStatus->Nullable.toOption)
    Analytics.metric(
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
          <Ui.ErrorScreen
            title={l(Lingui.msgTag`Error getting the latest data.`)}
            message={AccountSecurityUi.cleanError(error)}
            onPressTryAgain=refetch
          />
        | _ =>
          <Bindings.NativeView style={Style.Array([U.flex1, U.justifyCenter, U.alignCenter])}>
            <SettingsActivityUi.Loader size=#xl />
          </Bindings.NativeView>
        }
      : <Ui.ErrorScreen
          title={l(Lingui.msgTag`Not available on this platform.`)}
          message={l(Lingui.msgTag`Please use the native app to import your contacts.`)}
        />}
  </SettingsScreenUi.Screen>
})

let make = \"FindContactsSettingsScreen"
