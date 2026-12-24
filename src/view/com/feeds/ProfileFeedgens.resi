type props = {
  ref?: React.ref<Null.t<ProfileSectionUi.sectionRef>>,
  did: string,
  scrollElRef: ProfileSectionUi.listRef,
  headerOffset: float,
  enabled?: bool,
  style?: Bindings.NativeStyle.t,
  testID?: string,
  setScrollViewTag: ProfileSectionUi.tagSetter,
}

let \"ProfileFeedgens": React.component<props>
let make: React.component<props>
