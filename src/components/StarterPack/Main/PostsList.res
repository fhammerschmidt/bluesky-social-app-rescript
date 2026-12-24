type props = {
  ref?: Bindings.ReactRef.t<ProfileSectionUi.sectionRef>,
  listUri: string,
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
}

let \"PostsListImpl" = ({listUri, headerHeight, scrollElRef}: props, ref) => {
  let l = Bindings.Lingui.useLingui().translate
  StarterPackMainUi.useScrollToTop(ref, scrollElRef, headerHeight)
  let renderPostsEmpty = React.useCallback1(
    () =>
      <StarterPackMainUi.EmptyState
        icon={EmptyStateUi.componentIcon(SvgIconHashtag.\"HashtagWide_Stroke1_Corner0_Rounded")}
        iconSize=#"2xl"
        message={l(Bindings.Lingui.msgTag`This feed is empty.`)}
      />,
    [l],
  )
  <Bindings.NativeView>
    <StarterPackMainUi.PostFeed
      enabled=true
      feed={"list|" ++ listUri}
      pollInterval=60000.
      scrollElRef
      renderEmptyState=renderPostsEmpty
      headerOffset=headerHeight
    />
  </Bindings.NativeView>
}

let \"PostsList" = Bindings.ReactState.forwardRefWithRefs(\"PostsListImpl")
let make = \"PostsList"
