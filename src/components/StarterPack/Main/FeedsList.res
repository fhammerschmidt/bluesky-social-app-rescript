module Style = Bindings.NativeStyle
module Ui = RescriptUi

type props = {
  ref?: Bindings.ReactRef.t<ProfileSectionUi.sectionRef>,
  feeds: array<RescriptAtproto.FeedView.t>,
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
}

let keyExtractor = RescriptAtproto.FeedView.uri

let \"FeedsListImpl" = ({feeds, headerHeight, scrollElRef}: props, ref) => {
  let (initialHeaderHeight, _) = Bindings.ReactState.useFloatState(headerHeight)
  let bottomBarOffset = ProfileStarterPacksUi.useBottomBarOffset(20.)
  let t = Ui.useTheme()
  StarterPackMainUi.useScrollToTop(ref, scrollElRef, headerHeight)
  let renderItem = ({Bindings.NativeControls.FlatList.item: item, index}) =>
    <Bindings.NativeView
      style={Style.Array([
        Ui.pLg,
        ProfileFollowListUi.isWeb || index != 0 ? Ui.borderT : Style.False,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <FeedCard view=item />
    </Bindings.NativeView>
  <StarterPackMainUi.List
    data=feeds
    renderItem
    keyExtractor
    ref=scrollElRef
    headerOffset=headerHeight
    listFooterComponent={<Bindings.NativeView
      style={Style.Array([
        Style.Object(
          dict{"height": Bindings.JsValue.toUnknown(initialHeaderHeight + bottomBarOffset)},
        ),
      ])}
    />}
    showsVerticalScrollIndicator=false
    desktopFixedHeight=true
  />
}

let \"FeedsList" = Bindings.ReactState.forwardRefWithRefs(\"FeedsListImpl")
let make = \"FeedsList"
