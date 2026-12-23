module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

type props = {
  activeTab: int,
  setActiveTab: int => unit,
  query: string,
  filters: SearchParams.filters,
  hasFilters: bool,
  fromMe: bool,
  headerHeight: float,
  focusSearchInput: option<SearchQueryManager.tab> => unit,
}

module Results = {
  type props = {
    query: string,
    filters: SearchParams.filters,
    hasFilters: bool,
    fromMe: bool,
    activeTab: int,
    headerHeight: float,
    onPageSelected: int => unit,
  }

  @module("#/screens/Search/SearchResults") external make: React.component<props> = "SearchResults"
}

module Explore = {
  type props = {focusSearchInput: option<SearchQueryManager.tab> => unit, headerHeight: float}
  @module("#/screens/Search/Explore") external make: React.component<props> = "Explore"
}

type session = {hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"

module Center = {
  type props = {children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Center"
}

module MagnifyingGlass = {
  type props = {strokeWidth: float, size: float, style: Style.t}
  @module("#/lib/icons") external make: React.component<props> = "MagnifyingGlassIcon"
}

@module("#/alf") @scope("atoms") external py4xl: Style.t = "py_4xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"

let \"SearchScreenInner" = React.component((props: props) => {
  let {
    activeTab,
    setActiveTab,
    query,
    filters,
    hasFilters,
    fromMe,
    headerHeight,
    focusSearchInput,
  } = props
  let t = Ui.useTheme()
  let {hasSession} = useSession()
  let {gtTablet} = JoinRequestUi.useBreakpoints()

  if query !== "" || hasFilters {
    <Results
      query
      filters
      hasFilters
      fromMe
      activeTab
      headerHeight
      onPageSelected={index => setActiveTab(index)}
    />
  } else if hasSession {
    <Explore focusSearchInput headerHeight />
  } else {
    <Center>
      <View style=Ui.flex1>
        {gtTablet
          ? <View
              style={Style.Array([
                SearchResultsUi.borderB,
                Style.Object(t.atoms.border_contrast_low),
                TopicPickerUi.pxLg,
                DraftUi.ptSm,
                SearchResultsUi.pbLg,
              ])}
            >
              <Ui.Text style={Style.Array([Ui.text2xl, fontBold])}>
                {Lingui.trans(Lingui.msg({message: "Search"}))}
              </Ui.Text>
            </View>
          : React.null}
        <View style={Style.Array([Ui.alignCenter, Ui.justifyCenter, py4xl, Ui.gapLg])}>
          <MagnifyingGlass
            strokeWidth=3. size=60. style={Style.Object(t.atoms.text_contrast_medium)}
          />
          <Ui.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium), Ui.textMd])}>
            {Lingui.trans(Lingui.msg({message: "Find posts, users, and feeds on Bluesky"}))}
          </Ui.Text>
        </View>
      </View>
    </Center>
  }
})

let \"SearchScreenInner" = React.memo(\"SearchScreenInner")
