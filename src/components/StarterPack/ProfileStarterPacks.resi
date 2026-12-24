type props = {
  ref?: Bindings.ReactRef.t<ProfileSectionUi.sectionRef>,
  scrollElRef: ProfileSectionUi.listRef,
  did: string,
  headerOffset: float,
  enabled?: bool,
  style?: Bindings.NativeStyle.t,
  testID?: string,
  setScrollViewTag: ProfileSectionUi.tagSetter,
  isMe: bool,
  emptyStateMessage?: Nullable.t<string>,
  emptyStateButton?: ProfileSectionUi.emptyStateButton,
  emptyStateIcon?: EmptyStateUi.icon,
}

let \"ProfileStarterPacks": React.component<props>
let make: React.component<props>
