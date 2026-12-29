module Ui = RescriptUi
module Style = NativeStyle

type handle = {scrollToTopAndRefresh: unit => unit}
type phase = Loading | Failed | Waiting | Catalog(array<UseAtmosphereAppsQuery.app>)

let filterByCategory = (apps: array<UseAtmosphereAppsQuery.app>, key) =>
  if key === "all" {
    apps
  } else {
    Array.filter(apps, app => app.category === Some(key))
  }

@react.component
let make = (~ref=?) => {
  let theme = Ui.useTheme()
  let scrollRef = Reanimated.useAnimatedRef()
  let {translate} = Lingui.useLingui()
  let query = UseAtmosphereAppsQuery.useAtmosphereAppsQuery()
  let data = query->ReactQuery.fullData
  let isError = query->ReactQuery.fullErrorFlagObserved
  let isPending = query->ReactQuery.fullPendingObserved
  let refetch = query->ReactQuery.fullRefetch
  let refetchFeatured =
    UseAtmosphereAppsQuery.useAtmosphereFeaturedAppsQuery()->ReactQuery.fullRefetch
  let (selectedKey, setSelectedKey) = ReactState.useStringState("all")
  let (isRefreshing, setIsRefreshing) = ReactState.useBoolState(false)
  let analytics = PostUi.useAnalytics()
  let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
  let dragProgress = Reanimated.useSharedValue(0.0)
  let metrics = UseLoadMetrics.useLoadMetrics({
    hasData: Option.isSome(data),
    isError,
    itemCount: data->Option.mapOr(0, Array.length),
  })
  let categoryDefinitions = Array.concat(
    [{TabPills.key: "all", label: translate(Lingui.msgTag`For you`)}],
    AtmosphereAppCategories.useAtmosphereAppCategories(),
  )
  // Only For you and categories represented in the current catalog are visible.
  let categories =
    categoryDefinitions->Array.filter(({key}) =>
      key === "all" ||
        data->Option.mapOr(false, apps => apps->Array.some(app => app.category === Some(key)))
    )
  let selectedIndex = Array.findIndex(categories, ({key}) => key === selectedKey)
  React.useEffect2(() => {
    Reanimated.set(
      dragProgress,
      Reanimated.withTimingNoConfigValue(Math.max(0.0, Int.toFloat(selectedIndex))),
    )
    if selectedIndex === -1 {
      setSelectedKey("all")
    }
    None
  }, (selectedIndex, dragProgress))
  let refetchAll = () => Promise.all([refetch(), refetchFeatured()])
  let onRefresh = NativeControl.createAwaitFinallyGuard(
    () => {
      metrics.logRefresh()
      setIsRefreshing(true)
    },
    refetchAll,
    reason => JsExn.throw(reason),
    () => setIsRefreshing(false),
  )
  ReactState.useImperativeHandleEveryRenderRef(ref->Option.getOr(ReactRef.Undefined), () => {
    scrollToTopAndRefresh: () => {
      if AppEnv.isWeb {
        BrowserNavigation.scrollWindowToTop({top: 0.0})
      } else {
        scrollRef.current
        ->Nullable.toOption
        ->Option.forEach(scroll => Reanimated.scrollToY(scroll, {y: 0.0, animated: true}))
      }
      metrics.logRefresh()
      refetchAll()->ignore
    },
  })
  let refreshControl =
    <NativeControls.RefreshControl
      refreshing=isRefreshing
      onRefresh
      tintColor={Ui.color(theme.atoms.text)}
      titleColor={Ui.color(theme.atoms.text)}
    />
  let errorMessage =
    <ErrorMessage
      message={translate(Lingui.msgTag`Could not load Atmosphere content. Please try again.`)}
      onPressTryAgain={() => refetch()->ignore}
    />
  let phase = switch data {
  | Some(data) => Catalog(data)
  | None if isPending => Loading
  | None if isError => Failed
  | None => Waiting
  }
  <AtmosphereAppsUi.Content
    ref=scrollRef
    testID="atmosphereAppsTab"
    alwaysBounceVertical=true
    refreshControl
    contentContainerStyle={Style.Array([Ui.pbXl])}
  >
    {switch phase {
    | Loading =>
      <NativeView
        testID="atmosphereAppsTabLoading"
        accessible=true
        accessibilityRole=#progressbar
        accessibilityLabel={translate(Lingui.msgTag`Loading Atmosphere content`)}
        accessibilityHint=""
        style={Style.Array([Ui.alignCenter, Ui.justifyCenter, Ui.py5xl])}
      >
        <SearchResultsUi.Loader size=#xl />
      </NativeView>
    | Failed => errorMessage
    | Waiting => React.null
    | Catalog(data) =>
      let activeKey = selectedIndex === -1 ? "all" : selectedKey
      let apps = filterByCategory(data, activeKey)
      <NativeView style={Style.Array([Ui.gapLg, Ui.ptLg])}>
        {if isError {
          <NativeView style={Style.Array([Ui.pxLg])}>{errorMessage}</NativeView>
        } else {
          React.null
        }}
        <TabPills
          tabs=categories
          selectedTab=activeKey
          dragProgress
          onSelectTab={key => {
            if key !== activeKey {
              metricContext->Option.forEach(context =>
                PostUi.metric(
                  analytics,
                  "atmosphere:appsTab:categorySelected",
                  dict{
                    "tab": JsValue.toUnknown(context.tab),
                    "surface": JsValue.toUnknown(context.surface),
                    "category": JsValue.toUnknown(key),
                    "previousCategory": JsValue.toUnknown(activeKey),
                    "resultCount": JsValue.toUnknown(Array.length(filterByCategory(data, key))),
                  },
                )
              )
              setSelectedKey(key)
            }
          }}
          getAccessibilityHint={tab =>
            translate(Lingui.msgTag`Shows ${Lingui.Text(tab.label)} apps`)}
        />
        {if activeKey === "all" && Array.length(apps) > 0 {
          <AppsForYou apps />
        } else {
          <NativeView>
            {if Array.length(apps) > 0 {
              React.array(
                Array.mapWithIndex(SortApps.sortByKnownFollowers(apps), (app, position) =>
                  <AtmosphereAppsUi.AppListCard
                    key=app.id
                    app
                    metric={AtmosphereAppMetric.getAppMetric({
                      app,
                      position,
                      selectedCategory: activeKey,
                    })}
                  />
                ),
              )
            } else {
              <Ui.Text
                style={Style.Array([
                  Ui.textCenter,
                  Ui.leadingSnug,
                  Ui.pyXl,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string(translate(Lingui.msgTag`No apps in this category yet.`))}
              </Ui.Text>
            }}
          </NativeView>
        }}
      </NativeView>
    }}
  </AtmosphereAppsUi.Content>
}

let \"AtmosphereAppsTab" = make
