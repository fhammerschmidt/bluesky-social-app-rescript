module Style = NativeStyle

let lastSelectedInterest = ref("")
let lastSearchText = ref("")
let forYouTab = "all"
let popularInterests = Interests.popularInterests->Array.map(interest => (interest :> string))

module DialogInner = {
  type props = {guide?: ProgressGuide.guide}

  @react.componentWithProps
  let make = ({?guide}: props) => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let rawInterestsDisplayNames = Interests.useInterestsDisplayNames()
    let {data: preferences} = FollowGuideUi.usePreferencesQuery()
    let personalizedInterests = {
      let? Some(preferences) = Nullable.toOption(preferences)
      let? Some(interests) = Nullable.toOption(preferences.interests)
      Nullable.toOption(interests.tags)
    }
    let interests = React.useMemo2(() => {
      let keys = rawInterestsDisplayNames->Dict.keysToArray
      keys->JsArray.sort(InterestTabs.boostInterests(Nullable.Value(popularInterests)))->ignore
      keys
      ->JsArray.sort(InterestTabs.boostInterests(Nullable.fromOption(personalizedInterests)))
      ->ignore
      [forYouTab, ...keys]
    }, (rawInterestsDisplayNames, personalizedInterests))
    let interestsDisplayNames = React.useMemo2(() =>
      dict{
        "all": translate(Lingui.msgTag`For You`),
        ...rawInterestsDisplayNames,
      }
    , (translate, rawInterestsDisplayNames))
    let (selectedInterest, setSelectedInterest) = ReactState.useLazyStringState(() =>
      JsValue.isTruthy(lastSelectedInterest.contents) ? lastSelectedInterest.contents : forYouTab
    )
    let (searchText, setSearchText) = ReactState.useStringState(lastSearchText.contents)
    let moderationOpts = PostUi.useModerationOpts()
    let listRef = React.useRef((Nullable.null: Nullable.t<FollowGuideUi.listMethods>))
    let (headerHeight, setHeaderHeight) = ReactState.useFloatState(0.)
    let {currentAccount} = SessionAccount.useSession()
    let currentDid = currentAccount->Option.map(account => account.SessionAccount.did)
    React.useEffect2(() => {
      lastSearchText.contents = searchText
      lastSelectedInterest.contents = selectedInterest
      None
    }, (searchText, selectedInterest))
    let isForYou = selectedInterest === forYouTab
    let {
      data: suggestions,
      isFetching: isFetchingSuggestions,
      error: suggestionsError,
    } = UseGetSuggestedUsersForSeeMoreQuery.useGetSuggestedUsersForSeeMoreQuery(
      Some({
        category: ?(isForYou ? None : Some(Null.Value(selectedInterest))),
        limit: 50.,
      }),
    )
    let {
      data: searchResults,
      isFetching: isFetchingSearchResults,
      error: searchResultsError,
      isError: isSearchResultsError,
    } = ActorSearchQueries.useActorSearch({
      enabled: JsValue.isTruthy(searchText),
      query: searchText,
    })
    let hasSearchText = JsValue.isTruthy(searchText)
    let resultsKey = hasSearchText ? searchText : selectedInterest
    let items = ReactState.useMemo11(() => {
      let results = hasSearchText
        ? searchResults
          ->Nullable.toOption
          ->Option.map(data => data.pages->Array.flatMap(page => page.ActorSearchQueries.actors))
        : suggestions->Nullable.toOption->Option.map(data => data.actors)
      let phase = if isFetchingSuggestions || isFetchingSearchResults {
        FollowGuideItems.Fetching
      } else if (
        (hasSearchText && JsValue.isTruthy(searchResultsError)) ||
          (!hasSearchText && JsValue.isTruthy(suggestionsError))
      ) {
        FollowGuideItems.NetworkIssue
      } else {
        switch results {
        | Some(results) if results->Array.length > 0 => FollowGuideItems.Profiles(results)
        | _ => FollowGuideItems.NetworkIssue
        }
      }
      FollowGuideItems.build(
        ~phase,
        ~resultsKey,
        ~currentDid,
        ~hasSearchText,
        ~isFetchingSearch=isFetchingSearchResults,
        ~isSearchError=isSearchResultsError,
        ~networkMessage=() => translate(Lingui.msgTag`We're having network issues, try again`),
        ~noResultsMessage=() => translate(Lingui.msgTag`No results`),
      )
    }, (
      translate,
      suggestions,
      suggestionsError,
      isFetchingSuggestions,
      searchResults,
      searchResultsError,
      isFetchingSearchResults,
      currentDid,
      hasSearchText,
      resultsKey,
      isSearchResultsError,
    ))
    let isGuide = guide->Option.isSome
    let recIdForLogging = hasSearchText
      ? None
      : suggestions->Nullable.toOption->Option.flatMap(data => data.recId)
    let recSource = hasSearchText ? Some(#Search) : None
    let renderItems = React.useCallback4(({FollowGuideUi.InnerFlatList.item: item, index}) =>
      switch item {
      | FollowGuideItems.Profile({profile}) =>
        <FollowGuidePresentation.FollowProfileCard
          profile
          moderationOpts={Nullable.getUnsafe(moderationOpts)}
          noBorder={index === 0}
          position=index
          recSource=?recSource
          recId=?recIdForLogging
          isGuide
        />
      | Placeholder({key}) => <FollowGuidePresentation.ProfileCardSkeleton key />
      | Empty({key, message}) => <FollowGuidePresentation.Empty key message />
      | Error(_) => React.null
      }
    , (moderationOpts, hasSearchText, recIdForLogging, isGuide))
    let seenProfilesRef = React.useRef(Set.make())
    let onViewableItemsChanged = FollowGuideUi.useNonReactiveCallback(({viewableItems}) => {
      for token of Array.asIterable(viewableItems) {
        switch token.FollowGuideUi.item {
        | FollowGuideItems.Profile({profile}) =>
          let did = ProfileModeration.did(profile)
          if !(seenProfilesRef.current->Set.has(did)) {
            seenProfilesRef.current->Set.add(did)
            let position = items->Array.findIndex(item =>
              switch item {
              | FollowGuideItems.Profile({profile}) => ProfileModeration.did(profile) === did
              | _ => false
              }
            )
            analytics->PostUi.metric(
              "suggestedUser:seen",
              dict{
                "logContext": JsValue.toUnknown(
                  isGuide ? "ProgressGuide" : "SeeMoreSuggestedUsers",
                ),
                "recSource": JsValue.toUnknown(recSource),
                "recId": JsValue.toUnknown(recIdForLogging),
                "position": JsValue.toUnknown(position !== -1 ? position : 0),
                "suggestedDid": JsValue.toUnknown(did),
                "category": JsValue.toUnknown(
                  selectedInterest === forYouTab ? Null.null : Null.Value(selectedInterest),
                ),
              },
            )
          }
        | _ => ()
        }
      }
    })
    let viewabilityConfig = React.useMemo0(() => {"itemVisiblePercentThreshold": 50.})
    let onSelectTab = React.useCallback2(interest => {
      setSelectedInterest(interest)
      setSearchText("")
      listRef.current
      ->Nullable.toOption
      ->Option.forEach(list => list->AddMembersFlowUi.scrollToOffset({offset: 0., animated: false}))
    }, (setSelectedInterest, setSearchText))
    // The original React Compiler keeps FlatList’s header element stable.
    let listHeader = React.useMemo5(
      () =>
        <FollowGuidePresentation.Header
          ?guide
          listRef
          searchText
          onSelectTab
          setHeaderHeight
          setSearchText
          interests
          selectedInterest
          interestsDisplayNames
        />,
      (guide, interests, interestsDisplayNames, searchText, selectedInterest),
    )
    <FollowGuideUi.InnerFlatList
      ref=listRef
      data=items
      renderItem=renderItems
      listHeaderComponent=listHeader
      stickyHeaderIndices={[0]}
      keyExtractor=FollowGuideItems.key
      style={Style.Array([
        RescriptUi.px0,
        RescriptUi.web(
          Style.Array([
            RescriptUi.py0,
            Style.Object(
              dict{"height": JsValue.toUnknown("100vh"), "maxHeight": JsValue.toUnknown(600)},
            ),
          ]),
        ),
        RescriptUi.native(Style.Object(dict{"height": JsValue.toUnknown("100%")})),
      ])}
      webInnerContentContainerStyle=RescriptUi.py0
      webInnerStyle={Style.Array([
        RescriptUi.py0,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(500), "minWidth": JsValue.toUnknown(200)}),
      ])}
      keyboardDismissMode=#"on-drag"
      scrollIndicatorInsets={{"top": headerHeight}}
      initialNumToRender=8
      maxToRenderPerBatch=8
      onViewableItemsChanged
      viewabilityConfig
    />
  }
}

type props = {guide: ProgressGuide.guide, showArrow?: bool}

@react.componentWithProps
let make = ({guide, ?showArrow}: props) => {
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let control = BadgeUi.useDialogControl()
  let {gtPhone} = RescriptUi.useBreakpoints()
  <>
    <FollowGuideUi.Button
      label={translate(Lingui.msgTag`Find people to follow`)}
      onPress={() => {
        control->BadgeUi.openDialog
        analytics->PostUi.metric("progressGuide:followDialog:open", dict{})
      }}
      size={gtPhone ? #small : #large}
      color=#primary
    >
      <FollowGuideUi.ButtonText>
        {Lingui.trans(Lingui.msgTag`Find people to follow`)}
      </FollowGuideUi.ButtonText>
      {showArrow->Option.getOr(false)
        ? <FollowGuideUi.Icon icon={SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"} />
        : React.null}
    </FollowGuideUi.Button>
    <FollowGuideUi.Outer control nativeOptions={{"fullHeight": true}}>
      <FollowGuideUi.Handle />
      <DialogInner guide />
    </FollowGuideUi.Outer>
  </>
}

let \"FollowDialog" = make

module WithoutGuide = {
  type props = {control: BadgeUi.dialogControl}

  @react.componentWithProps
  let make = ({control}: props) =>
    <FollowGuideUi.Outer control nativeOptions={{"fullHeight": true}}>
      <FollowGuideUi.Handle />
      <DialogInner />
    </FollowGuideUi.Outer>
}

let \"FollowDialogWithoutGuide" = WithoutGuide.make
