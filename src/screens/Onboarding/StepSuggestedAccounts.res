module U = OnboardingContactsUi
module Ui = RescriptUi
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Query = Bindings.ReactQuery
module Observe = Bindings.IntersectionObserver
module ButtonText = BadgeUi.ButtonText
module Button = U.Button
module ButtonIcon = InterestTabsUi.ButtonIcon
module CardOuter = SearchResultsUi.Outer
module CardHeader = SearchResultsUi.Header
module CardNameAndHandle = SearchResultsUi.NameAndHandle
module CardDescription = ExploreRecommendationsUi.Description

type client
@module("#/state/session") external usePdsClient: unit => client = "usePdsClient"
@module("#/state/session") external useAppviewClient: unit => client = "useAppviewClient"

@module("#/screens/Onboarding/onboardingFollow")
external bulkWriteFollows: (client, client, array<string>) => promise<Map.t<string, string>> =
  "bulkWriteFollows"

type shadow = {followingUri: option<string>}

@module("#/state/cache/profile-shadow")
external updateProfileShadow: (Query.client, string, shadow) => unit = "updateProfileShadow"

type toastOptions = {@as("type") kind: [#success | #error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"
type errorOptions = {safeMessage: unknown}
@module("#/logger") @scope("logger") external logError: (string, errorOptions) => unit = "error"
type suggested = {actors: array<Profile.view>, recId: option<string>}
type options = {category: Nullable.t<string>, search: bool, overrideInterests: array<string>}

type query = {
  data: option<suggested>,
  isLoading: bool,
  error: Nullable.t<unknown>,
  isRefetching: bool,
  refetch: unit => promise<unknown>,
}

@module("#/screens/Search/util/useSuggestedOnboardingUsers")
external useSuggestedOnboardingUsers: options => query = "useSuggestedOnboardingUsers"

type breakpoint = {gtMobile: bool}
@module("#/alf") external useBreakpoints: unit => breakpoint = "useBreakpoints"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external borderY: Style.t = "border_y"
@module("#/alf") @scope("atoms") external borderX: Style.t = "border_x"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external pt2xl: Style.t = "pt_2xl"
@module("#/alf") @scope(("tokens", "space")) external spaceXl: float = "xl"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module Title = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingTitleText"
}

module Admonition = {
  type props = {@as("type") kind: [#error | #apology], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module CardAvatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options, disabledPreview: bool}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module CardFollow = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    withIcon: bool,
    logContext: [#OnboardingSuggestedAccounts],
    onFollow: unit => unit,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "FollowButton"
}

module InterestTabs = {
  let make = InterestTabs.\"InterestTabs"
}

let sortedInterests = (displayNames, selected) =>
  displayNames
  ->Dict.keysToArray
  ->Bindings.JsArray.sort(ExploreRecommendationsUi.boostPopular(Interests.popularInterests))
  ->Bindings.JsArray.sort(ExploreRecommendationsUi.boostInterests(Nullable.make(selected)))

module TabBar = {
  type props = {
    selectedInterest: Null.t<string>,
    onSelectInterest: Null.t<string> => unit,
    selectedInterests: array<string>,
    hideDefaultTab?: bool,
    defaultTabLabel?: string,
  }

  let make = React.component((props: props) => {
    let {
      selectedInterest,
      onSelectInterest,
      selectedInterests,
      ?hideDefaultTab,
      ?defaultTabLabel,
    } = props
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let interestsDisplayNames = Interests.useInterestsDisplayNames()
    let interests = sortedInterests(interestsDisplayNames, selectedInterests)
    let hide = hideDefaultTab->Option.getOr(false)
    <InterestTabs
      interests={hide ? interests : ["all"]->Array.concat(interests)}
      selectedInterest={switch selectedInterest {
      | Null.Value(value) if value != "" => value
      | _ => hide ? interests->Array.getUnsafe(0) : "all"
      }}
      onSelectTab={tab => {
        ax->PostUi.metric("onboarding:suggestedAccounts:tabPressed", dict{"tab": V.toUnknown(tab)})
        onSelectInterest(tab == "all" ? Null.null : Null.make(tab))
      }}
      interestsDisplayNames={hide
        ? interestsDisplayNames
        : dict{
            "all": switch defaultTabLabel {
            | Some(label) if label != "" => label
            | _ => l(Lingui.msgTag`For You`)
            },
            ...interestsDisplayNames,
          }}
      gutterWidth={SearchQueryManager.isWeb ? 0. : spaceXl}
    />
  })
}

module SuggestedProfileCard = {
  type props = {
    profile: Profile.view,
    moderationOpts: Profile.options,
    position: int,
    category: Null.t<string>,
    onSeen: (string, int) => unit,
    recSource: option<string>,
    recId: option<string>,
  }

  let make = React.component((props: props) => {
    let {profile, moderationOpts, position, category, onSeen, recSource, recId} = props
    let t = Ui.useTheme()
    let ax = PostUi.useAnalytics()
    let cardRef = React.useRef(Null.null)
    let hasTrackedRef = React.useRef(false)
    React.useEffect3(() => {
      switch cardRef.current {
      | Null.Value(node) if !hasTrackedRef.current =>
        if SearchQueryManager.isWeb && Observe.available() {
          let observerRef = ref(Nullable.undefined)
          let observer = Observe.make(
            entries => {
              if (
                entries->Array.get(0)->Option.mapOr(false, entry => entry.Observe.isIntersecting) &&
                  !hasTrackedRef.current
              ) {
                hasTrackedRef.current = true
                onSeen(Profile.did(profile), position)
                switch observerRef.contents {
                | Nullable.Value(observer) => Observe.disconnect(observer)
                | _ => ()
                }
              }
            },
            {threshold: 0.5},
          )
          observerRef := Nullable.make(observer)
          observer->Observe.observe(node)
          Some(() => Observe.disconnect(observer))
        } else {
          let timeout = Bindings.Timer.setTimeout(
            () => {
              if !hasTrackedRef.current {
                hasTrackedRef.current = true
                onSeen(Profile.did(profile), position)
              }
            },
            500.,
          )
          Some(() => Bindings.Timer.clearTimeout(timeout))
        }
      | _ => None
      }
    }, (onSeen, Profile.did(profile), position))
    <View.RefView
      ref=cardRef
      style={Style.Array([
        Ui.wFull,
        Ui.pyLg,
        pxXl,
        position != 0 ? ExploreRecommendationsUi.borderT : Style.False,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <CardOuter>
        <CardHeader>
          <CardAvatar profile moderationOpts disabledPreview=true />
          <CardNameAndHandle profile moderationOpts />
          <CardFollow
            profile
            moderationOpts
            withIcon=false
            logContext=#OnboardingSuggestedAccounts
            onFollow={() =>
              ax->PostUi.metric(
                "suggestedUser:follow",
                dict{
                  "logContext": V.toUnknown("Onboarding"),
                  "location": V.toUnknown("Card"),
                  "recSource": V.toUnknown(recSource),
                  "recId": V.toUnknown(recId),
                  "position": V.toUnknown(position),
                  "suggestedDid": V.toUnknown(Profile.did(profile)),
                  "category": V.toUnknown(category),
                },
              )}
          />
        </CardHeader>
        <CardDescription profile numberOfLines=3. />
      </CardOuter>
    </View.RefView>
  })
}

type props = {key?: string}

let make = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let t = Ui.useTheme()
  let {gtMobile} = useBreakpoints()
  let moderationOpts = PostUi.useModerationOpts()
  let appviewClient = useAppviewClient()
  let pdsClient = usePdsClient()
  let {currentAccount} = StarterPackCardUi.useSession()
  let queryClient = Query.useQueryClient()
  let {state, dispatch} = State.useOnboardingInternalState()
  let (selectedInterest, setSelectedInterest) = Bindings.ReactState.useNullStringState(Null.null)
  let (followedUsers, setFollowedUsers) = React.useState(() => [])
  let {contentLanguages} = OnboardingRootUi.useLanguagePrefs()
  let useFullExperience = React.useMemo1(
    () =>
      contentLanguages->Array.length == 0 ||
        Bindings.LanguageMatch.basicFilterMany("en", contentLanguages)->Array.length > 0,
    [contentLanguages],
  )
  let interestsDisplayNames = Interests.useInterestsDisplayNames()
  let interests = sortedInterests(
    interestsDisplayNames,
    state.interestsStepResults.selectedInterests,
  )
  let {
    data: suggestedUsers,
    isLoading,
    error,
    isRefetching,
    refetch,
  } = useSuggestedOnboardingUsers({
    category: switch selectedInterest {
    | Null.Value(value) if value != "" => Nullable.make(value)
    | _ => useFullExperience ? Nullable.null : interests->Array.get(0)->Nullable.fromOption
    },
    search: !useFullExperience,
    overrideInterests: state.interestsStepResults.selectedInterests,
  })
  let isError = V.isTruthy(error)
  let isEmpty =
    !isLoading && suggestedUsers->Option.mapOr(false, users => users.actors->Array.length == 0)
  let recSource = useFullExperience ? None : Some("Search")
  let recId = suggestedUsers->Option.flatMap(users => users.recId)
  let followableDids = suggestedUsers->Option.mapOr([], users =>
    users.actors
    ->Array.filter(
      user =>
        Some(Profile.did(user)) !==
          currentAccount->Nullable.toOption->Option.map(account => account.did) &&
        !BlockedAndMuted.isBlockedOrBlocking(user) &&
        !V.isTruthy(BlockedAndMuted.isMuted(user)) &&
        !(
          Profile.viewer(user)
          ->Nullable.toOption
          ->Option.mapOr(false, viewer => V.isTruthy(viewer.following))
        ) &&
        !(followedUsers->Array.includes(Profile.did(user))),
    )
    ->Array.map(Profile.did)
  )
  let {mutate: followAll, isPending: isFollowingAll} = Query.useActionMutation({
    onMutate: () => {
      ax->PostUi.metric(
        "onboarding:suggestedAccounts:followAllPressed",
        dict{
          "tab": V.toUnknown(selectedInterest->Null.toOption->Option.getOr("all")),
          "numAccounts": V.toUnknown(followableDids->Array.length),
        },
      )
      followableDids->Array.forEachWithIndex((did, i) =>
        ax->PostUi.metric(
          "suggestedUser:follow",
          dict{
            "logContext": V.toUnknown("Onboarding"),
            "location": V.toUnknown("FollowAll"),
            "recSource": V.toUnknown(recSource),
            "recId": V.toUnknown(recId),
            "position": V.toUnknown(i),
            "suggestedDid": V.toUnknown(did),
            "category": V.toUnknown(selectedInterest),
          },
        )
      )
    },
    mutationFn: async () => {
      followableDids->Array.forEach(did =>
        updateProfileShadow(queryClient, did, {followingUri: Some("pending")})
      )
      let uris = await Wait.wait(1000., bulkWriteFollows(pdsClient, appviewClient, followableDids))
      followableDids->Array.forEach(did =>
        updateProfileShadow(queryClient, did, {followingUri: uris->Map.get(did)})
      )
      followableDids
    },
    onSuccess: newlyFollowed => {
      showToast(l(Lingui.msgTag`Followed all accounts!`), {kind: #success})
      setFollowedUsers(followed => followed->Array.concat(newlyFollowed))
    },
    onError: e => {
      logError(
        "Failed to follow all suggested accounts during onboarding",
        {safeMessage: V.toUnknown(e)},
      )
      showToast(
        l(Lingui.msgTag`Failed to follow all suggested accounts, please try again`),
        {kind: #error},
      )
    },
  })
  let canFollowAll = followableDids->Array.length > 0 && !isFollowingAll
  let seenProfilesRef = React.useRef(Set.make())
  let onProfileSeen = React.useCallback4((did, position) => {
    if !(seenProfilesRef.current->Set.has(did)) {
      seenProfilesRef.current->Set.add(did)
      ax->PostUi.metric(
        "suggestedUser:seen",
        dict{
          "logContext": V.toUnknown("Onboarding"),
          "recSource": V.toUnknown(recSource),
          "recId": V.toUnknown(recId),
          "position": V.toUnknown(position),
          "suggestedDid": V.toUnknown(did),
          "category": V.toUnknown(selectedInterest),
        },
      )
    }
  }, (ax, selectedInterest, recId, useFullExperience))
  React.useEffect1(() => {
    if V.isTruthy(error) {
      logError(
        "Failed to fetch suggested accounts during onboarding",
        {safeMessage: V.toUnknown(error)},
      )
    }
    None
  }, [error])
  <View style={Style.Array([alignStart, Ui.gapSm])} testID="onboardingInterests">
    <U.Position />
    <Title>
      {Lingui.trans(
        Lingui.msg({
          message: "Suggested for you",
          comment: "Accounts suggested to the user for them to follow",
        }),
      )}
    </Title>
    <View
      style={Style.Array([
        Ui.overflowHidden,
        U.mtSm,
        SearchQueryManager.isWeb
          ? Style.Array([
              Ui.maxWFull,
              Ui.web(Style.Object(dict{"minHeight": V.toUnknown("100vh")})),
            ])
          : Style.Object(dict{"marginHorizontal": V.toUnknown(spaceXl *. -1.)}),
        Ui.flex1,
        Ui.justifyStart,
      ])}
    >
      <TabBar
        selectedInterest
        onSelectInterest=setSelectedInterest
        defaultTabLabel={l(
          Lingui.msg({message: "All", comment: "the default tab in the interests tab bar"}),
        )}
        selectedInterests=state.interestsStepResults.selectedInterests
      />
      {switch moderationOpts {
      | Nullable.Value(moderationOpts) if !isLoading =>
        if isError {
          <View style={Style.Array([Ui.flex1, pxXl, pt2xl])}>
            <Admonition kind=#error>
              {Lingui.trans(
                Lingui.msg({message: "An error occurred while fetching suggested accounts."}),
              )}
            </Admonition>
          </View>
        } else if isEmpty {
          <View style={Style.Array([Ui.flex1, pxXl, pt2xl])}>
            <Admonition kind=#apology>
              {Lingui.trans(
                Lingui.msg({
                  message: "Sorry, we're unable to load account suggestions at this time.",
                }),
              )}
            </Admonition>
          </View>
        } else {
          <View
            style={Style.Array([
              Ui.flex1,
              Ui.mtMd,
              borderY,
              Style.Object(t.atoms.border_contrast_low),
              SearchQueryManager.isWeb
                ? Style.Array([borderX, roundedSm, Ui.overflowHidden])
                : Style.False,
            ])}
          >
            {switch suggestedUsers {
            | Some(users) =>
              React.array(
                users.actors->Array.mapWithIndex((user, position) =>
                  <SuggestedProfileCard
                    key={Profile.did(user)}
                    profile=user
                    moderationOpts
                    position
                    category=selectedInterest
                    onSeen=onProfileSeen
                    recSource
                    recId
                  />
                ),
              )
            | None => React.null
            }}
          </View>
        }
      | _ =>
        <View
          style={Style.Array([
            Ui.flex1,
            Ui.mtMd,
            Ui.alignCenter,
            Ui.justifyCenter,
            Style.Object(dict{"minHeight": V.toUnknown(400)}),
          ])}
        >
          <AddMembersFlowUi.Loader size=#xl />
        </View>
      }}
    </View>
    <U.Controls>
      {if isError {
        <View style={Style.Array([Ui.gapMd, gtMobile ? Ui.flexRow : Ui.flexCol])}>
          <Button
            disabled=isRefetching
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Retry`)}
            onPress={() => refetch()->ignore}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Retry"}))}</ButtonText>
            <ButtonIcon
              icon=SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"
            />
          </Button>
          <Button
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Skip to next step`)}
            onPress={() => dispatch(State.Next({}))}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Skip"}))}</ButtonText>
          </Button>
        </View>
      } else {
        <View style={Style.Array([Ui.gapMd, gtMobile ? Ui.flexRow : Ui.flexCol])}>
          <Button
            disabled={!canFollowAll}
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Follow all accounts`)}
            onPress={() => followAll()}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Follow all"}))}</ButtonText>
            <ButtonIcon
              icon={isFollowingAll ? loaderIcon : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"}
            />
          </Button>
          <Button
            disabled=isFollowingAll
            color=#primary
            size=#large
            label={l(Lingui.msgTag`Continue to next step`)}
            onPress={() => dispatch(State.Next({}))}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Continue"}))}</ButtonText>
          </Button>
        </View>
      }}
    </U.Controls>
  </View>
})

let \"StepSuggestedAccounts" = make
