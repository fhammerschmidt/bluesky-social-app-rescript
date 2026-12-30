module Style = NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = NativeView
type props = {moderationOpts: ProfileModeration.options, optedOutDids: Set.t<string>}

let keyExtractor = item =>
  switch Nullable.make(item) {
  | Nullable.Value(profile) =>
    Nullable.make(ProfileModeration.did(profile))->Nullable.toOption->Option.getOr("")
  | _ => ""
  }

let notLabeler = profile =>
  !(
    ProfileModeration.associated(profile)->Option.mapOr(false, assoc =>
      JsValue.isTruthy(assoc.labeler)
    )
  )

let \"StepProfiles" = React.component(({moderationOpts, optedOutDids}: props) => {
  let t = Ui.useTheme()
  let (state, dispatch) = StarterPackWizardState.useWizardState()
  let (query, setQuery) = ReactState.useStringState("")
  let {screenReaderEnabled} = PollEditorUi.useA11y()
  let {
    data: topPages,
    fetchNextPage,
    isLoading: isLoadingTopPages,
  } = ActorSearchQueries.useActorSearch({query: encodeURIComponent("*")})
  let topFollowers =
    topPages
    ->Nullable.toOption
    ->Option.map(data => data.pages->Array.flatMap(page => page.actors)->Array.filter(notLabeler))
  let {
    data: resultsUnfiltered,
    isFetching: isFetchingResults,
  } = ActorAutocomplete.useActorAutocompleteQuery(query, Some(true), Some(12.))
  let results =
    resultsUnfiltered->Nullable.toOption->Option.map(profiles => profiles->Array.filter(notLabeler))
  let isLoading = isLoadingTopPages || isFetchingResults
  let renderItem = ({item}: NativeControls.FlatList.item<ProfileModeration.view>) =>
    <WizardListCard.ProfileCard
      profile=item
      btnType=#checkbox
      state
      dispatch
      moderationOpts
      subjectOptedOut={optedOutDids->Set.has(ProfileModeration.did(item))}
    />
  <ScreenTransitionUi
    style={Style.Array([Ui.flex1])} direction=state.transitionDirection enabledWeb=true
  >
    <View style={Style.Array([Ui.borderB, Style.Object(t.atoms.border_contrast_medium)])}>
      <View
        style={Style.Array([
          Ui.pySm,
          Ui.pxMd,
          Style.Object(dict{"height": JsValue.toUnknown(60.)}),
        ])}
      >
        <StarterPackWizardUi.SearchInput
          value=query onChangeText=setQuery onClearText={() => setQuery("")}
        />
      </View>
    </View>
    <StarterPackWizardUi.SearchList
      data={JsValue.isTruthy(query) ? results : topFollowers}
      renderItem
      keyExtractor
      renderScrollComponent={props =>
        React.jsx(NativeKeyboardController.awareScrollView, dict{...props})}
      keyboardShouldPersistTaps=#handled
      disableFullWindowScroll=true
      sideBorders=false
      style={Style.Array([Ui.flex1])}
      onEndReached={!JsValue.isTruthy(query) && !screenReaderEnabled
        ? Some(() => fetchNextPage()->ignore)
        : None}
      onEndReachedThreshold={AppEnv.isNative ? 2.0 : 0.25}
      keyboardDismissMode=#"on-drag"
      listEmptyComponent={<View style={Style.Array([Ui.flex1, Ui.alignCenter, Ui.mtLg, Ui.pxLg])}>
        {isLoading
          ? <StarterPackWizardUi.Loader size=#lg />
          : <Ui.Text
              style={Style.Array([
                Ui.fontSemiBold,
                Ui.textLg,
                Ui.textCenter,
                Ui.mtLg,
                Ui.leadingSnug,
              ])}
            >
              {JsValue.isTruthy(query)
                ? Lingui.trans(Lingui.msgTag`Nobody was found. Try searching for someone else.`)
                : React.null}
            </Ui.Text>}
      </View>}
    />
  </ScreenTransitionUi>
})

let make = \"StepProfiles"
