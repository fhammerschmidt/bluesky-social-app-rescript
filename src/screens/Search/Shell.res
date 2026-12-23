module U = SearchShellUi
module Q = SearchQueryManager
module V = Bindings.JsValue
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module State = Bindings.ReactState
module Nav = Bindings.ReactNavigation
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated
module Profile = Bindings.ProfileModeration

module AdvancedSearch = {
  let make = AdvancedSearchDialog.\"AdvancedSearchDialog"
}

module SearchInner = {
  let make = SearchScreenInner.\"SearchScreenInner"
}

module Autocomplete = {
  let make = AutocompleteResults.\"AutocompleteResults"
}

module History = {
  let make = SearchHistory.\"SearchHistory"
}

type props = {
  queryParam: string,
  testID: string,
  fixedParams?: SearchParams.filters,
  navButton?: [#back | #menu],
  inputPlaceholder?: string,
  isExplore?: bool,
}

let \"SearchScreenShell" = React.component((props: props) => {
  let {queryParam, testID, ?fixedParams, ?navButton, ?inputPlaceholder, ?isExplore} = props
  let navButton = navButton->Option.getOr(#menu)
  let ax = PostUi.useAnalytics()
  let t = Ui.useTheme()
  let {gtMobile} = JoinRequestUi.useBreakpoints()
  let navigation = Q.useNavigation()
  let route = Q.useRoute()
  let textInput = React.useRef(Nullable.null)
  let {translate: l} = Lingui.useLingui()
  let {currentAccount} = U.useSession()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let isFocused = Nav.useIsFocused()
  U.useViewportZoomLock({enabled: isFocused})

  let tabParam = route.params->Nullable.toOption->Option.flatMap(U.tab)
  let (activeTab, setActiveTab) = State.useLazyIntState(() => Q.getTabIndex(tabParam))
  let {query, fromMe, filters, setFilters, hasFilters} = Q.useQueryManager({
    initialQuery: queryParam,
    fixedParams,
  })
  let (searchText, setSearchText) = State.useStringState(query)
  let searchTextRef = React.useRef(searchText)
  let updateSearchText = React.useCallback0(text => {
    searchTextRef.current = text
    setSearchText(text)
  })
  // On web the anchored dropdown owns its own query.
  let {items: autocompleteItems, isFetching: isAutocompleteFetching} = U.useAutocomplete({
    kind: #profile,
    query: U.isNative ? searchText : "",
  })
  let (showAutocomplete, setShowAutocomplete) = State.useBoolState(false)
  let {
    termHistory,
    accountHistory,
    accountHistoryProfiles,
    updateSearchHistory,
    updateProfileHistory,
    deleteSearchHistoryItem,
    deleteProfileHistoryItem,
    clearAllHistory,
  } = SearchHistoryState.useHistory(
    ax,
    currentAccount->Nullable.toOption->Option.map(account => account.did)->Nullable.fromOption,
  )
  let showFilters = (query !== "" || hasFilters) && !showAutocomplete
  let onChangeLang = React.useCallback2(lang => {
    let next = dict{...filters}
    U.setLang(next, lang === "" ? None : Some(lang))
    setFilters(next)
  }, (filters, setFilters))
  let (headerHeight, setHeaderHeight) = State.useFloatState(0.)
  let headerRef = React.useRef(Nullable.null)
  React.useLayoutEffect0(() => {
    if Q.isWeb {
      switch headerRef.current {
      | Nullable.Value(header) => setHeaderHeight((header->View.getBoundingClientRect).height)
      | _ => ()
      }
    }
    None
  })
  React.useEffect2(() => {
    if U.isNative {
      updateSearchText(query)
    }
    None
  }, (query, updateSearchText))
  Nav.useFocusEffect(
    U.useNonReactiveCallback(() =>
      if Q.isWeb {
        updateSearchText(query)
      }
    ),
  )
  let {
    onPressClearQuery,
    onChangeText,
    onPressCancelSearch,
    onSubmit,
    onSubmitAdvanced,
    onAutocompleteResultPress,
    handleHistoryItemClick,
    handleProfileClick,
    onSelectProfile,
    onSelectSearch,
    onSoftReset,
    onSearchInputFocus,
    focusSearchInput,
  } = SearchShellActions.useActions({
    ax,
    navigation,
    route,
    textInput,
    searchTextRef,
    filters,
    queryClient,
    updateSearchText,
    setShowAutocomplete,
    updateSearchHistory,
    updateProfileHistory,
  })
  Nav.useFocusEffectCleanup(React.useCallback1(() => U.listenSoftReset(onSoftReset), [onSoftReset]))
  let onShareSearch = React.useCallback4(() => {
    let url = Bindings.Url.make("https://bsky.app")
    url->Bindings.Url.setPathname("/search")
    if query !== "" {
      url->Bindings.Url.searchParams->Bindings.Url.set("q", query)
    }
    SearchParams.definedFilterParams(filters)
    ->Dict.toArray
    ->Array.forEach(((key, value)) => url->Bindings.Url.searchParams->Bindings.Url.set(key, value))
    ax->PostUi.metric(
      "search:shareLink:press",
      dict{"filterCount": V.toUnknown(SearchParams.countActiveFilters(filters))},
    )
    Bindings.ExpoClipboard.setStringAsync(url->Bindings.Url.toString)
    ->Bindings.BrowserMedia.thenWithRejection(
      _ => U.showToast(l(Lingui.msg({message: "Copied link to clipboard"})), {kind: #success}),
      _ => U.showToast(l(Lingui.msg({message: "Failed to copy link"})), {kind: #error}),
    )
    ->ignore
  }, (ax, query, filters, l))
  let showHeader = !gtMobile || navButton !== #menu
  let renderControls = () =>
    <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
      <AdvancedSearch disabled={activeTab > 1} q=searchText filters onSubmit=onSubmitAdvanced />
      <U.ShareButton
        accessibilityRole=#button
        size=#small
        color=#secondary
        shape=#round
        label={l(Lingui.msg({message: "Share this search"}))}
        onPress=onShareSearch
      >
        <U.ButtonIcon icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"} />
      </U.ShareButton>
    </View>

  <U.Screen testID>
    <View.RefLayout
      ref=headerRef
      onLayout={evt =>
        if Q.isWeb {
          setHeaderHeight(evt.nativeEvent["layout"].height)
        }}
      style={Style.Array([
        Ui.relative,
        Ui.z10,
        Ui.web(Style.Object(dict{"position": V.toUnknown("sticky"), "top": V.toUnknown(0)})),
      ])}
    >
      <U.Center style={Style.Object(t.atoms.bg)}>
        {showHeader
          ? <View style={Style.Object(dict{"marginBottom": V.toUnknown(U.xsSpace *. -1.)})}>
              <U.HeaderOuter noBottomBorder=true>
                {navButton === #menu
                  ? React.jsx(U.MenuButton.make, dict{})
                  : React.jsx(U.BackButton.make, dict{})}
                <U.HeaderContent align=#left>
                  <U.TitleText>
                    {isExplore->Option.getOr(false)
                      ? Lingui.trans(Lingui.msg({message: "Explore"}))
                      : Lingui.trans(Lingui.msg({message: "Search"}))}
                  </U.TitleText>
                </U.HeaderContent>
                {showFilters ? renderControls() : <U.Slot />}
              </U.HeaderOuter>
            </View>
          : React.null}
        <View style={Style.Array([TopicPickerUi.pxLg, DraftUi.ptSm, U.pbSm, Ui.overflowHidden])}>
          <View style={Style.Array([Ui.gapSm])}>
            {query !== "" && !showAutocomplete
              ? <U.DetectedLanguages
                  query
                  filters
                  sort={activeTab === 1 ? #latest : #top}
                  enabled={activeTab === 0 || activeTab === 1}
                  onPressLanguage=onChangeLang
                />
              : React.null}
            <View
              style={Style.Array([Ui.wFull, Ui.flexRow, LanguagePickerUi.alignStretch, Ui.gapSm])}
            >
              <View style={Style.Array([Ui.flex1, Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
                {showAutocomplete
                  ? <U.CancelButton
                      label={l(Lingui.msg({message: "Cancel search"}))}
                      size=#small
                      variant=#ghost
                      color=#secondary
                      shape=#round
                      style={Style.Array([Ui.pxSm])}
                      onPress=onPressCancelSearch
                      hitSlop=Ui.hitSlop10
                    >
                      <U.ButtonIcon
                        icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} size=#lg
                      />
                    </U.CancelButton>
                  : React.null}
                <View style={Style.Array([Ui.flex1])}>
                  <U.SearchInput
                    testID="searchScreenInput"
                    ref=textInput
                    value=searchText
                    onFocus=onSearchInputFocus
                    onChangeText
                    onClearText=onPressClearQuery
                    onSubmitEditing={onSubmit(#typed)}
                    placeholder={switch inputPlaceholder {
                    | Some(value) => value
                    | None => l(Lingui.msg({message: "Search"}))
                    }}
                    hitSlop={{...Ui.hitSlop20, top: 0.}}
                    hotkey=true
                    fixedParams={fixedParams->Option.isSome}
                    onSelectProfile
                    onSelectSearch
                  />
                </View>
              </View>
              {showFilters && !showHeader ? renderControls() : React.null}
            </View>
          </View>
        </View>
      </U.Center>
    </View.RefLayout>
    <View style={Style.Array([Ui.flex1, Ui.relative])}>
      <View style={Style.Array([Ui.flex1, Ui.web(showAutocomplete ? U.hidden : Style.False)])}>
        <SearchInner
          key={SearchParams.readFilter(filters, #lang)->Nullable.toOption->Option.getOr("")}
          activeTab
          setActiveTab
          query
          filters
          hasFilters
          fromMe
          headerHeight
          focusSearchInput
        />
      </View>
      {showAutocomplete && fixedParams->Option.isNone
        ? <Animated.ModalTransitionView
            entering={U.nativeAnimation(
              Animated.fadeInDown->Animated.easeBuilder(Animated.out(Animated.cubic)),
            )}
            exiting={U.nativeAnimation(
              Animated.fadeOutDown->Animated.easeBuilder(Animated.out(Animated.cubic)),
            )}
            style={Ui.platform({
              web: Style.Array([Ui.flex1]),
              native: Style.Array([Style.Object(t.atoms.bg), Ui.absolute, SearchInputUi.inset0]),
            })}
            accessibilityViewIsModal=true
            accessibilityRole=#list
          >
            {searchText !== "" && U.isNative
              ? <Autocomplete
                  items=autocompleteItems
                  isFetching=isAutocompleteFetching
                  searchText
                  onSubmit={onSubmit(#autocomplete)}
                  onResultPress=onAutocompleteResultPress
                  onProfileClick=handleProfileClick
                />
              : <History
                  searchHistory=termHistory
                  selectedProfiles={accountHistoryProfiles
                  ->Option.map(data =>
                    data.profiles->Array.filter(p => accountHistory->Array.includes(Profile.did(p)))
                  )
                  ->Option.getOr([])}
                  onItemClick=handleHistoryItemClick
                  onProfileClick=handleProfileClick
                  onRemoveItemClick=deleteSearchHistoryItem
                  onRemoveProfileClick=deleteProfileHistoryItem
                  onClearAll=clearAllHistory
                />}
          </Animated.ModalTransitionView>
        : React.null}
    </View>
  </U.Screen>
})
