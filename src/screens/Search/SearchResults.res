module Style = NativeStyle
module Ui = RescriptUi
module Pages = SearchResultPages

type props = {
  query: string,
  filters: SearchParams.filters,
  hasFilters: bool,
  fromMe: bool,
  activeTab: int,
  onPageSelected: int => unit,
  headerHeight: float,
}

type section = {title: string, component: React.element}

@react.componentWithProps
let make = (
  {query, filters, hasFilters, fromMe, activeTab, onPageSelected, headerHeight}: props,
) => {
  let {translate} = Lingui.useLingui()
  let hasPostFilters = SearchParams.hasPostOnlyFilters(filters) || fromMe
  let activePage = hasPostFilters && activeTab > 1 ? 0 : activeTab
  let tabShape = hasPostFilters ? "filtered" : "plain"
  let sections = React.useMemo6(() => {
    if !JsValue.isTruthy(query) && !hasFilters {
      []
    } else {
      let postSections = [
        {
          title: translate(Lingui.msgTag`Top`),
          component: <Pages.PostResults
            query filters hasFilters sort=#top active={activePage === 0}
          />,
        },
        {
          title: translate(Lingui.msgTag`Latest`),
          component: <Pages.PostResults
            query filters hasFilters sort=#latest active={activePage === 1}
          />,
        },
      ]
      if hasPostFilters {
        postSections
      } else {
        postSections->Array.concat([
          {
            title: translate(Lingui.msgTag`People`),
            component: <Pages.PeopleResults query active={activePage === 2} />,
          },
          {
            title: translate(Lingui.msgTag`Feeds`),
            component: <Pages.FeedResults query active={activePage === 3} />,
          },
          {
            title: translate(Lingui.msgTag`Starter Packs`),
            component: <Pages.PackResults query active={activePage === 4} />,
          },
        ])
      }
    }
  }, (translate, query, filters, hasFilters, hasPostFilters, activePage))
  let selectedPage = activePage > sections->Array.length - 1 ? 0 : activePage
  let panels = React.useMemo1(() =>
    sections
    ->Array.mapWithIndex((section, index) =>
      <NativeView key={Int.toString(index)}>{section.component}</NativeView>
    )
    ->React.array
  , [sections])
  <Pager
    key=tabShape
    onPageSelected
    initialPage=selectedPage
    renderTabBar={(
      {selectedPage, ?onSelect, ?tabBarAnchor, dragProgress, dragState}: Pager.tabBarInput,
    ) =>
      <Layout.CenterView
        style={Style.Array([
          Ui.z10,
          Ui.web(
            Style.Array([Ui.sticky, Style.Object(dict{"top": JsValue.toUnknown(headerHeight)})]),
          ),
        ])}
      >
        <PagerTabBarUi
          items={sections->Array.map(section => section.title)}
          selectedPage
          ?onSelect
          ?tabBarAnchor
          dragProgress
          dragState
        />
      </Layout.CenterView>}
  >
    {panels}
  </Pager>
}

let make = React.memo(make)
let \"SearchResults" = make
