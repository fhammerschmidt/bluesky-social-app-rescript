module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
type props = {moderationOpts: Bindings.ProfileModeration.options}
let keyExtractor = RescriptAtproto.FeedView.uri

// The original TS assertion treats savedFeeds as a present array. Keep its
// native absent-receiver failure if a completed query has no data.
@send
external concatAbsentSavedFeeds: (
  option<array<RescriptAtproto.FeedView.t>>,
  array<RescriptAtproto.FeedView.t>,
) => array<RescriptAtproto.FeedView.t> = "concat"

let \"StepFeeds" = React.component(({moderationOpts}: props) => {
  let t = Ui.useTheme()
  let (state, dispatch) = StarterPackWizardState.useWizardState()
  let (query, setQuery) = Bindings.ReactState.useStringState("")
  let throttledQuery = UseThrottledValue.useThrottledValue(query, 500.)
  let {screenReaderEnabled} = PollEditorUi.useA11y()
  let savedResult = FeedQueries.useSavedFeeds()
  let isFetchedSavedFeeds = Bindings.ReactQuery.isFetchedAfterMount(savedResult)
  let savedFeeds = Bindings.ReactQuery.fullData(savedResult)->Option.map(data =>
    data.feeds->Array.filterMap(
      item =>
        switch item {
        | FeedQueries.Feed({view})
          if RescriptAtproto.FeedView.uri(view) !== WizardListCard.discoverFeedUri =>
          Some(view)
        | _ => None
        },
    )
  )
  let {
    data: popularFeedsPages,
    fetchNextPage,
    isLoading: isLoadingPopularFeeds,
  } = FeedQueries.useGetPopularFeedsQuery(Nullable.make({FeedQueries.limit: 30.0}))
  let popularFeeds =
    popularFeedsPages
    ->Nullable.toOption
    ->Option.mapOr([], data => data.pages->Array.flatMap(FeedQueries.pageFeeds))
  // Saved feeds are displayed immediately, then nonduplicate popular feeds.
  let suggestedFeeds = switch savedFeeds {
  | Some(saved) =>
    Some(
      saved->Array.concat(
        popularFeeds->Array.filter(feed =>
          !(
            saved->Array.some(
              sf => RescriptAtproto.FeedView.uri(sf) === RescriptAtproto.FeedView.uri(feed),
            )
          )
        ),
      ),
    )
  | None if isFetchedSavedFeeds => Some(concatAbsentSavedFeeds(savedFeeds, []))
  | None => None
  }
  let {
    data: searchedFeedsPages,
    fetchNextPage: fetchNextSearchedFeedsPage,
    hasNextPage: hasNextSearchedFeedsPage,
    isFetching: isFetchingSearchedFeeds,
    isFetchingNextPage: isFetchingNextSearchedFeedsPage,
  } = FeedQueries.usePopularFeedsSearch({query: throttledQuery})
  let searchedFeeds = React.useMemo1(() =>
    searchedFeedsPages
    ->Nullable.toOption
    ->Option.mapOr([], data => data.pages->Array.flatMap(FeedQueries.pageFeeds))
  , [searchedFeedsPages])
  let isLoading = !isFetchedSavedFeeds || isLoadingPopularFeeds || isFetchingSearchedFeeds
  let renderItem = ({item}: Bindings.NativeControls.FlatList.item<RescriptAtproto.FeedView.t>) =>
    <WizardListCard.FeedCard generator=item btnType=#checkbox state dispatch moderationOpts />
  <ScreenTransitionUi
    style={Style.Array([Ui.flex1])} direction=state.transitionDirection enabledWeb=true
  >
    <View style={Style.Array([Ui.borderB, Style.Object(t.atoms.border_contrast_medium)])}>
      <View
        style={Style.Array([
          Ui.pySm,
          Ui.pxMd,
          Style.Object(dict{"height": Bindings.JsValue.toUnknown(60.)}),
        ])}
      >
        <StarterPackWizardUi.SearchInput
          value=query onChangeText={value => setQuery(value)} onClearText={() => setQuery("")}
        />
      </View>
    </View>
    <StarterPackWizardUi.SearchList
      data={Bindings.JsValue.isTruthy(query) ? Some(searchedFeeds) : suggestedFeeds}
      renderItem
      keyExtractor
      onEndReached={!screenReaderEnabled
        ? Some(
            () => {
              if Bindings.JsValue.isTruthy(query) {
                if hasNextSearchedFeedsPage {
                  fetchNextSearchedFeedsPage()->ignore
                }
              } else {
                fetchNextPage()->ignore
              }
            },
          )
        : None}
      onEndReachedThreshold=2.0
      keyboardDismissMode=#"on-drag"
      renderScrollComponent={props =>
        React.jsx(Bindings.NativeKeyboardController.awareScrollView, dict{...props})}
      keyboardShouldPersistTaps=#handled
      disableFullWindowScroll=true
      sideBorders=false
      style={Style.Object(dict{"flex": Bindings.JsValue.toUnknown(1.)})}
      listFooterComponent=?{Bindings.JsValue.isTruthy(query)
        ? Some(
            <Lists.Footer
              hasNextPage=hasNextSearchedFeedsPage
              isFetchingNextPage=isFetchingNextSearchedFeedsPage
            />,
          )
        : None}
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
              {Lingui.trans(Lingui.msgTag`No feeds found. Try searching for something else.`)}
            </Ui.Text>}
      </View>}
    />
  </ScreenTransitionUi>
})

let make = \"StepFeeds"
