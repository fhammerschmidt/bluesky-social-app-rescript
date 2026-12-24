module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  ref?: React.ref<Null.t<ProfileSectionUi.sectionRef>>,
  feed: string,
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
  isFocused: bool,
  isOwner: bool,
  onPressAddUser: unit => unit,
}

let \"FeedSection" = React.component((
  {?ref, feed, scrollElRef, headerHeight, isFocused, isOwner, onPressAddUser}: props,
) => {
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let (hasNew, setHasNew) = Bindings.ReactState.useBoolState(false)
  let (isScrolledDown, setIsScrolledDown) = Bindings.ReactState.useBoolState(false)
  let isScreenFocused = Bindings.ReactNavigation.useIsFocused()
  let l = Lingui.useLingui().translate
  let onScrollToTop = React.useCallback5(() => {
    ProfileSectionUi.scrollToTop(scrollElRef, headerHeight)
    queryClient
    ->Bindings.ReactQuery.resetQueriesKey({queryKey: ProfileSectionUi.feedKey(feed)})
    ->ignore
    setHasNew(false)
  }, (scrollElRef, headerHeight, queryClient, feed, setHasNew))
  Bindings.ReactState.useImperativeHandleEveryRender(ref, () => {
    ProfileSectionUi.scrollToTop: onScrollToTop,
  })
  React.useEffect2(
    () => isScreenFocused ? Some(SearchShellUi.listenSoftReset(onScrollToTop)) : None,
    (onScrollToTop, isScreenFocused),
  )
  let renderPostsEmpty = React.useCallback3(() =>
    <Bindings.NativeView style={Style.Array([RescriptUi.gapXl, RescriptUi.alignCenter])}>
      <ProfileListSectionUi.EmptyState
        icon=SvgIconHashtag.\"HashtagWide_Stroke1_Corner0_Rounded"
        iconSize=#"2xl"
        message={l(Lingui.msgTag`This feed is empty.`)}
      />
      {isOwner
        ? <ProfileListSectionUi.Button
            label={l(Lingui.msgTag`Start adding people`)}
            onPress=onPressAddUser
            color=#primary
            size=#small
          >
            <ProfileEditFormUi.ButtonIcon
              icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner0_Rounded"
            />
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Start adding people!`)}
            </ProfileListSectionUi.ButtonText>
          </ProfileListSectionUi.Button>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  , (l, onPressAddUser, isOwner))
  <Bindings.NativeView>
    <ProfileListSectionUi.PostFeed
      testID="listFeed"
      enabled=isFocused
      feed
      pollInterval=60000.
      disablePoll=hasNew
      scrollElRef
      onHasNew=setHasNew
      onScrolledDownChange=setIsScrolledDown
      renderEmptyState=renderPostsEmpty
      headerOffset=headerHeight
    />
    {isScrolledDown || hasNew
      ? <ProfileSectionUi.LoadLatestBtn
          onPress=onScrollToTop label={l(Lingui.msgTag`Load new posts`)} showIndicator=hasNew
        />
      : Bindings.ReactElements.falseNode}
  </Bindings.NativeView>
})

let make = \"FeedSection"
