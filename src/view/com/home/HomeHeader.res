module Lingui = Bindings.Lingui

type tabs = FeedTabs | WithExploreTail

let \"HomeHeader" = React.component((props: HomeHeaderUi.rawProps) => {
  let feeds = HomeHeaderUi.feeds(props)
  let onSelectProp = HomeHeaderUi.onSelect(props)
  let {hasSession} = BadgeUi.useSession()
  let {i18n, translate} = Lingui.useLingui()
  let navigation = Bindings.ReactNavigation.useNavigation()
  let tabs = React.useMemo2(() =>
    if (
      hasSession &&
      feeds->Bindings.JsArray.some(tab => tab.FeedNames.uri != FeedDefaultsUi.timeline.value)
    ) {
      FeedTabs
    } else {
      WithExploreTail
    }
  , (feeds, hasSession))
  let items = React.useMemo4(() => {
    let names = feeds->Bindings.JsArray.map(feed => FeedNames.getLocalizedFeedName(feed, i18n))
    switch tabs {
    | FeedTabs => names
    | WithExploreTail => names->Array.concat([translate(Lingui.msgTag`Feeds ✨`)])
    }
  }, (i18n, translate, tabs, feeds))
  let onPressFeedsLink = React.useCallback1(
    () => navigation->Bindings.ReactNavigation.navigate("Feeds"),
    [navigation],
  )
  let itemCount = Array.length(items)
  let onSelect = React.useCallback4(index => {
    switch tabs {
    | WithExploreTail if Int.toFloat(index) == Int.toFloat(itemCount) - 1. => onPressFeedsLink()
    | _ =>
      switch onSelectProp {
      | Nullable.Value(select) => select(index)->ignore
      | _ => ()
      }
    }
  }, (itemCount, onPressFeedsLink, onSelectProp, tabs))

  <HomeHeaderLayout tabBarAnchor={HomeHeaderUi.tabBarAnchor(props)}>
    <HomeHeaderUi.TabBar
      key={items->Bindings.JsArray.join(",")}
      onPressSelected={HomeHeaderUi.onPressSelected(props)}
      selectedPage={HomeHeaderUi.selectedPage(props)}
      onSelect
      testID={HomeHeaderUi.testID(props)}
      items
      dragProgress={HomeHeaderUi.dragProgress(props)}
      dragState={HomeHeaderUi.dragState(props)}
      transparent=true
    />
  </HomeHeaderLayout>
})

let make = \"HomeHeader"
