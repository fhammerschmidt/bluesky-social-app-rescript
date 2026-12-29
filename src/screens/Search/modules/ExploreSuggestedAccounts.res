module U = ExploreRecommendationsUi
module Profile = ProfileModeration
module Ui = RescriptUi
module V = JsValue
module Style = NativeStyle
module View = NativeView
module Lingui = Bindings.Lingui

type page = {actors: array<Profile.view>}
type data = {pages: array<page>}

type loadProps = {
  interest: Null.t<string>,
  data: Nullable.t<data>,
  isLoading: bool,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
}

type loadResult = {isReady: bool}

let useLoadEnoughProfiles = (props: loadProps) => {
  let {interest, data, isLoading, isFetchingNextPage, hasNextPage, fetchNextPage} = props
  let profileCount = switch data {
  | Nullable.Value(data) =>
    data.pages
    ->Array.flatMap(page =>
      page.actors->Array.filter(actor =>
        switch Profile.viewer(actor) {
        | Nullable.Value(viewer) => !V.isTruthy(viewer.following)
        | _ => true
        }
      )
    )
    ->Array.length
  | _ => 0
  }
  let isAnyLoading = isLoading || isFetchingNextPage
  let shouldFetchMore = profileCount <= 3 && hasNextPage && V.isTruthy(interest)
  React.useEffect4(() => {
    if shouldFetchMore && !isAnyLoading {
      U.logInfo("Not enough suggested accounts - fetching more")
      fetchNextPage()->ignore
    }
    None
  }, (shouldFetchMore, fetchNextPage, isAnyLoading, interest))
  {isReady: !shouldFetchMore}
}

type tabProps = {
  selectedInterest: Nullable.t<string>,
  onSelectInterest: Null.t<string> => unit,
  hideDefaultTab?: bool,
  defaultTabLabel: Nullable.t<string>,
}

let \"SuggestedAccountsTabBar" = React.component((props: tabProps) => {
  let {selectedInterest, onSelectInterest, ?hideDefaultTab, defaultTabLabel} = props
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let interestsDisplayNames = Interests.useInterestsDisplayNames()
  let {data: preferences} = U.usePreferencesQuery()
  let personalizedInterests = switch preferences {
  | Nullable.Value(preferences) =>
    switch preferences.interests {
    | Nullable.Value(interests) => interests.tags
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  let sorted =
    interestsDisplayNames
    ->Dict.keysToArray
    ->JsArray.sort(U.boostPopular(Interests.popularInterests))
    ->JsArray.sort(U.boostInterests(personalizedInterests))
  let hideDefaultTab = hideDefaultTab->Option.getOr(false)
  <U.InterestTabs
    interests={hideDefaultTab ? sorted : ["all"]->Array.concat(sorted)}
    selectedInterest={switch selectedInterest {
    | Nullable.Value(value) if value !== "" => value
    | _ => hideDefaultTab ? sorted->Array.getUnsafe(0) : "all"
    }}
    onSelectTab={tab => {
      ax->PostUi.metric("explore:suggestedAccounts:tabPressed", dict{"tab": V.toUnknown(tab)})
      onSelectInterest(tab === "all" ? Null.null : Null.make(tab))
    }}
    interestsDisplayNames={hideDefaultTab
      ? interestsDisplayNames
      : dict{
          "all": switch defaultTabLabel {
          | Nullable.Value(label) if label !== "" => label
          | _ => l(Lingui.msg({message: "For You"}))
          },
          ...interestsDisplayNames,
        }}
  />
})

type cardProps = {
  profile: Profile.view,
  moderationOpts: Profile.options,
  recId: Nullable.t<string>,
  position: float,
}

let \"SuggestedProfileCard" = React.component((props: cardProps) => {
  let {profile, moderationOpts, recId, position} = props
  let t = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  <U.ProfileLink
    profile
    style={Style.Array([Ui.flex1])}
    onPress={() =>
      ax->PostUi.metric(
        "suggestedUser:press",
        dict{
          "logContext": V.toUnknown("Explore"),
          "recId": V.toUnknown(recId),
          "position": V.toUnknown(position),
          "suggestedDid": V.toUnknown(Profile.did(profile)),
          "category": V.toUnknown(Nullable.null),
        },
      )}
  >
    {state => <>
      <ConversationSettingsUi.SubtleHover hover={state.hovered || state.pressed} />
      <View
        style={Style.Array([
          Ui.flex1,
          Ui.wFull,
          SearchResultsUi.pyLg,
          TopicPickerUi.pxLg,
          U.borderT,
          Style.Object(t.atoms.border_contrast_low),
        ])}
      >
        <SearchResultsUi.Outer>
          <SearchResultsUi.Header>
            <U.Avatar profile moderationOpts disableLink=SearchQueryManager.isWeb />
            <SearchResultsUi.NameAndHandle profile moderationOpts />
            <U.Follow
              profile
              moderationOpts
              withIcon=false
              logContext=#ExploreSuggestedAccounts
              onFollow={() =>
                ax->PostUi.metric(
                  "suggestedUser:follow",
                  dict{
                    "logContext": V.toUnknown("Explore"),
                    "location": V.toUnknown("Card"),
                    "recId": V.toUnknown(recId),
                    "position": V.toUnknown(position),
                    "suggestedDid": V.toUnknown(Profile.did(profile)),
                    "category": V.toUnknown(Nullable.null),
                  },
                )}
            />
          </SearchResultsUi.Header>
          <U.Description profile numberOfLines=2. />
        </SearchResultsUi.Outer>
      </View>
    </>}
  </U.ProfileLink>
})

let \"SuggestedProfileCard" = React.memo(\"SuggestedProfileCard")

module Tabs = {
  let make = \"SuggestedAccountsTabBar"
}

module ProfileCard = {
  let make = \"SuggestedProfileCard"
}
