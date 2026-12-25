type props = {
  ref?: ReactRef.t<ProfileSectionUi.sectionRef>,
  listUri: string,
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
}

let \"PostsListImpl" = ({listUri, headerHeight, scrollElRef}: props, ref) => {
  let l = Lingui.useLingui().translate
  StarterPackMainUi.useScrollToTop(ref, scrollElRef, headerHeight)
  let renderPostsEmpty = React.useCallback1(
    () =>
      <StarterPackMainUi.EmptyState
        icon={EmptyStateUi.componentIcon(SvgIconHashtag.\"HashtagWide_Stroke1_Corner0_Rounded")}
        iconSize=#"2xl"
        message={l(Lingui.msgTag`This feed is empty.`)}
      />,
    [l],
  )
  <NativeView>
    <StarterPackMainUi.PostFeed
      enabled=true
      feed={"list|" ++ listUri}
      pollInterval=60000.
      scrollElRef
      renderEmptyState=renderPostsEmpty
      headerOffset=headerHeight
    />
  </NativeView>
}

let \"PostsList" = ReactState.forwardRefWithRefs(\"PostsListImpl")
let make = \"PostsList"
