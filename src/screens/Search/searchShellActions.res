module Q = SearchQueryManager
module V = Bindings.JsValue
module Input = Bindings.NativeTextInput
module Profile = Bindings.ProfileModeration

@module("#/state/queries/profile")
external cacheProfile: (Bindings.ReactQuery.client, Profile.view) => unit =
  "unstableCacheProfileView"

type source = [#typed | #autocomplete]

type props = {
  ax: PostUi.analytics,
  navigation: Q.navigation,
  route: Q.route,
  textInput: React.ref<Nullable.t<Input.target>>,
  searchTextRef: React.ref<string>,
  filters: SearchParams.filters,
  queryClient: Bindings.ReactQuery.client,
  updateSearchText: string => unit,
  setShowAutocomplete: bool => unit,
  updateSearchHistory: (string, option<SearchParams.filters>) => unit,
  updateProfileHistory: Profile.view => unit,
}

type actions = {
  onPressClearQuery: unit => unit,
  onChangeText: string => unit,
  onPressCancelSearch: unit => unit,
  onSubmit: source => unit => unit,
  onSubmitAdvanced: (string, SearchParams.filters) => unit,
  onAutocompleteResultPress: unit => unit,
  handleHistoryItemClick: string => unit,
  handleProfileClick: Profile.view => unit,
  onSelectProfile: (Profile.view, int) => unit,
  onSelectSearch: string => unit,
  onSoftReset: unit => unit,
  onSearchInputFocus: unit => unit,
  focusSearchInput: option<Q.tab> => unit,
}

let useActions = (props: props): actions => {
  let {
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
  } = props
  let focus = () => textInput.current->Nullable.toOption->Option.forEach(Input.focus)
  let blur = () => textInput.current->Nullable.toOption->Option.forEach(Input.blur)

  let onPressClearQuery = React.useCallback3(() => {
    Q.scrollToTopWeb()
    if Q.isWeb {
      navigation->Q.replace(route.name, Q.withoutSearchParams(route.params))
    } else {
      updateSearchText("")
      navigation->Q.setParams(dict{...SearchParams.filtersToRouteParams(dict{}), "q": Some("")})
    }
    focus()
  }, (updateSearchText, navigation, route))

  let onChangeText = React.useCallback1(text => {
    Q.scrollToTopWeb()
    updateSearchText(text)
  }, [updateSearchText])

  let navigateToItem = React.useCallback4((item, itemFilters) => {
    let itemFilters = itemFilters->Option.getOr(filters)
    Q.scrollToTopWeb()
    setShowAutocomplete(false)
    updateSearchHistory(item, Some(itemFilters))
    if Q.isWeb {
      navigation->Q.push(
        route.name,
        dict{
          ...SearchParams.withoutFilterParams(route.params),
          ...SearchParams.definedFilterParams(itemFilters)->Dict.mapValues(V.toUnknown),
          "q": V.toUnknown(item),
        },
      )
    } else {
      blur()
      navigation->Q.setParams(
        dict{...SearchParams.filtersToRouteParams(itemFilters), "q": Some(item)},
      )
    }
  }, (updateSearchHistory, navigation, route, filters))

  let onPressCancelSearch = React.useCallback5(() => {
    Q.scrollToTopWeb()
    blur()
    setShowAutocomplete(false)
    if Q.isWeb {
      navigation->Q.replace(route.name, Q.withoutSearchParams(route.params))
    } else {
      updateSearchText("")
      navigation->Q.setParams(
        dict{...SearchParams.filtersToRouteParams(dict{}), "q": Some(""), "tab": None},
      )
    }
  }, (setShowAutocomplete, updateSearchText, navigation, route.params, route.name))

  let onSubmit = source =>
    () => {
      let nextQuery = searchTextRef.current
      ax->PostUi.metric(
        "search:query",
        dict{
          "source": V.toUnknown(source),
          "filterCount": V.toUnknown(SearchParams.countActiveFilters(filters)),
        },
      )
      navigateToItem(nextQuery, None)
    }

  let onSubmitAdvanced = React.useCallback5((text, nextFilters) => {
    Q.scrollToTopWeb()
    setShowAutocomplete(false)
    updateSearchText(text)
    updateSearchHistory(text, Some(nextFilters))
    ax->PostUi.metric(
      "search:query",
      dict{
        "source": V.toUnknown("typed"),
        "filterCount": V.toUnknown(SearchParams.countActiveFilters(nextFilters)),
      },
    )
    if Q.isWeb {
      navigation->Q.push(
        route.name,
        dict{
          ...SearchParams.withoutFilterParams(route.params),
          ...SearchParams.definedFilterParams(nextFilters)->Dict.mapValues(V.toUnknown),
          "q": V.toUnknown(text),
        },
      )
    } else {
      blur()
      navigation->Q.setParams(
        dict{...SearchParams.filtersToRouteParams(nextFilters), "q": Some(text)},
      )
    }
  }, (ax, navigation, route, updateSearchText, updateSearchHistory))

  let onAutocompleteResultPress = React.useCallback0(() =>
    if Q.isWeb {
      setShowAutocomplete(false)
    } else {
      blur()
    }
  )

  let handleHistoryItemClick = React.useCallback2(item => {
    let {q, filters: itemFilters} = SearchParams.parseHistoryEntry(item)
    updateSearchText(q)
    navigateToItem(q, Some(itemFilters))
  }, (navigateToItem, updateSearchText))

  let handleProfileClick = React.useCallback3(profile => {
    updateSearchText("")
    cacheProfile(queryClient, profile)
    setTimeout(() => updateProfileHistory(profile), 400)->ignore
  }, (updateProfileHistory, queryClient, updateSearchText))

  let onSelectProfile = React.useCallback3((profile, position) => {
    ax->PostUi.metric(
      "search:autocomplete:press",
      dict{"profileDid": V.toUnknown(Profile.did(profile)), "position": V.toUnknown(position)},
    )
    handleProfileClick(profile)
    navigation->Q.navigateProfile(#Profile, {name: Profile.handle(profile)})
  }, (ax, handleProfileClick, navigation))

  let onSelectSearch = React.useCallback4(value => {
    ax->PostUi.metric(
      "search:query",
      dict{
        "source": V.toUnknown("typed"),
        "filterCount": V.toUnknown(SearchParams.countActiveFilters(filters)),
      },
    )
    updateSearchText(value)
    navigateToItem(value, None)
  }, (ax, filters, navigateToItem, updateSearchText))

  let onSoftReset = React.useCallback4(() => {
    if Q.isWeb {
      navigation->Q.replace(route.name, Q.withoutSearchParams(route.params))
    } else {
      updateSearchText("")
      navigation->Q.setParams(
        dict{...SearchParams.filtersToRouteParams(dict{}), "q": Some(""), "tab": None},
      )
      focus()
    }
  }, (navigation, route.name, route.params, updateSearchText))

  let onSearchInputFocus = React.useCallback1(() => {
    if Q.isWeb {
      // Avoid iPad jump from initially focused result list.
      Bindings.NativeView.requestAnimationFrame(() => setShowAutocomplete(true))->ignore
    } else {
      setShowAutocomplete(true)
    }
  }, [setShowAutocomplete])

  let focusSearchInput = React.useCallback2(tab => {
    focus()
    switch tab {
    | Some(tab) =>
      if Q.isWeb {
        let openParams = route.params->Nullable.toOption->Option.getOr(dict{})
        navigation->Q.setOpenParams(dict{...openParams, "tab": V.toUnknown(tab)})
      } else {
        navigation->Q.setOpenParams(dict{"tab": V.toUnknown(tab)})
      }
    | None => ()
    }
  }, (navigation, route))

  {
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
  }
}
