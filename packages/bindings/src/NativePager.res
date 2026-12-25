type t
type pageSelection = {position: int}
type pageSelectedEvent = {nativeEvent: pageSelection}

type props = {
  ref?: React.ref<Null.t<t>>,
  style: NativeStyle.t,
  initialPage: int,
  onPageSelected: pageSelectedEvent => unit,
  scrollEnabled?: bool,
  overdrag?: bool,
  onPageScrollStateChanged?: {"nativeEvent": {"pageScrollState": string}} => unit,
  children: React.element,
}

@module("react-native-pager-view") external make: React.component<props> = "default"
@send external setPage: (t, int) => unit = "setPage"
