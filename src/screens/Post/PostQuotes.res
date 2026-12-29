module Style = NativeStyle

let atom = name => Alf.atoms->Dict.getUnsafe(name)
type viewMetric = {uri: string, quoteSort: QuoteQueryCache.sort}
type section = {title: string, component: React.element}

module Tab = {
  @react.component
  let make = (~uri, ~quoteSort, ~active) => {
    let metadata = Analytics.utils.useMeta(Some({postQuotes: {uri, quoteSort}}))
    <Analytics.ProviderView metadata=?metadata>
      <PostQuotesList uri quoteSort active />
    </Analytics.ProviderView>
  }
}

module Sorted = {
  @react.component
  let make = (~uri, ~header) => {
    let {translate: l} = Lingui.useLingui()
    let analytics = Analytics.useAnalytics()
    let (activeTab, setActiveTab) = ReactState.useDataDispatchState(0)
    let setActiveTab = ReactState.dispatchValue(setActiveTab)
    let trackTabView = AppList.useVoidCallback(() => {
      let quoteSort = activeTab === 0 ? #top : #latest
      analytics.metric("post:quotes:view", ({uri, quoteSort}: viewMetric), None)
    })
    React.useEffect3(() => {
      trackTabView()
      None
    }, (activeTab, trackTabView, uri))
    let sections = React.useMemo3((): array<section> => [
      {
        title: l(Lingui.msgTag`Top`),
        component: <Tab uri quoteSort=#top active={activeTab === 0} />,
      },
      {
        title: l(Lingui.msgTag`Latest`),
        component: <Tab uri quoteSort=#latest active={activeTab === 1} />,
      },
    ], (l, uri, activeTab))
    <Pager
      onPageSelected=setActiveTab
      initialPage=0
      renderTabBar={tab =>
        <Layout.CenterView
          style={Style.Array([
            atom("z_10"),
            AlfSdk.webStyle(
              Style.Array([atom("sticky"), Style.Object(dict{"top": JsValue.toUnknown(0)})]),
            ),
          ])}
        >
          {header}
          {React.jsx(
            TabBar.make,
            ObjectSpread.copyUpdate(
              {
                TabBar.items: sections->Array.map(section => section.title),
                selectedPage: tab.selectedPage,
              },
              () => tab,
            ),
          )}
        </Layout.CenterView>}
    >
      {React.array(
        sections->Array.mapWithIndex((section, index) =>
          <NativeView key={Int.toString(index)}>{section.component}</NativeView>
        ),
      )}
    </Pager>
  }
}

type props = {route: {params: {name: string, rkey: string}}}

@react.componentWithProps
let make = ({route}: props) => {
  let {name, rkey} = route.params
  let uri =
    UrlHelpers.makeRecordUri(
      name,
      "app.bsky.feed.post",
      rkey,
    )->RescriptAtproto.AtUri.uriStringToString
  let post = PostQueries.usePostQuery(Some(uri))->ReactQuery.fullData
  PostThreadUi.useSetPostTitle(post->Option.map(PostModeration.author)->Nullable.fromOption)
  let header =
    <LayoutHeader.OuterView noBottomBorder=true>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        <LayoutHeader.TitleTextView>
          {Lingui.trans(Lingui.msgTag`Quotes`)}
        </LayoutHeader.TitleTextView>
        {switch post {
        | Some(post) =>
          <LayoutHeader.SubtitleTextView>
            {React.string(
              Lingui.pluralText(
                RescriptAtproto.PostView.quoteCount(post)->Nullable.toOption->Option.getOr(0.),
                {
                  one: "# quote",
                  other: "# quotes",
                },
              ),
            )}
          </LayoutHeader.SubtitleTextView>
        | None => ReactElements.falseNode
        }}
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView />
    </LayoutHeader.OuterView>
  <Layout.ScreenView>
    <Sorted uri header />
  </Layout.ScreenView>
}

let \"PostQuotesScreen" = make
