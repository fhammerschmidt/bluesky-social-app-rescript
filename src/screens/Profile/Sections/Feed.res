module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  ref?: React.ref<Null.t<ProfileSectionUi.sectionRef>>,
  feed: string,
  headerHeight: float,
  isFocused: bool,
  scrollElRef: ProfileSectionUi.listRef,
  ignoreFilterFor?: string,
  setScrollViewTag: ProfileSectionUi.tagSetter,
  emptyStateMessage?: string,
  emptyStateButton?: ProfileSectionUi.emptyStateButton,
  emptyStateIcon?: EmptyStateUi.icon,
  postFeedRef?: ProfileSectionUi.postFeedRef,
}

let profileEndOfFeed = () => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.wFull,
      ProfileSectionUi.py5xl,
      RescriptUi.borderT,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([Style.Object(t.atoms.text_contrast_medium), RescriptUi.textCenter])}
    >
      {Lingui.trans(Lingui.msgTag`End of feed`)}
    </RescriptUi.Text>
  </Bindings.NativeView>
}

let \"ProfileFeedSection" = React.component((
  {
    ?ref,
    feed,
    headerHeight,
    isFocused,
    scrollElRef,
    ?ignoreFilterFor,
    setScrollViewTag,
    ?emptyStateMessage,
    ?emptyStateButton,
    ?emptyStateIcon,
    ?postFeedRef,
  }: props,
) => {
  let l = Lingui.useLingui().translate
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let (hasNew, setHasNew) = Bindings.ReactState.useBoolState(false)
  let (isScrolledDown, setIsScrolledDown) = Bindings.ReactState.useBoolState(false)
  let shouldUseAdjustedNumToRender = feed->String.endsWith("posts_and_author_threads")
  let isVideoFeed = ProfileFollowListUi.isNative && feed->String.endsWith("posts_with_video")
  let adjustedInitialNumToRender = ProfileSectionUi.useAdjustedInitialNumToRender({
    "screenHeightOffset": headerHeight,
  })
  let onScrollToTop = React.useCallback5(() => {
    ProfileSectionUi.scrollToTop(scrollElRef, headerHeight)
    ProfileSectionUi.truncateAndInvalidate(queryClient, ProfileSectionUi.feedKey(feed))->ignore
    setHasNew(false)
  }, (scrollElRef, headerHeight, queryClient, feed, setHasNew))
  Bindings.ReactState.useImperativeHandleEveryRender(ref, () => {
    ProfileSectionUi.scrollToTop: onScrollToTop,
  })
  let renderPostsEmpty = React.useCallback4(() =>
    <Bindings.NativeView
      style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter, RescriptUi.alignCenter])}
    >
      <ProfileSectionUi.EmptyState
        style={Style.Object(dict{"width": Bindings.JsValue.toUnknown("100%")})}
        icon={switch emptyStateIcon {
        | Some(icon) if Bindings.JsValue.isTruthy(icon) => icon
        | _ => EmptyStateUi.componentIcon(SvgIconEditBig.\"EditBig_Stroke1_Corner0_Rounded")
        }}
        iconSize=#"3xl"
        message={switch emptyStateMessage {
        | Some(message) if Bindings.JsValue.isTruthy(message) => message
        | _ => l(Lingui.msgTag`No posts yet`)
        }}
        button=emptyStateButton
      />
    </Bindings.NativeView>
  , (l, emptyStateButton, emptyStateIcon, emptyStateMessage))
  ProfileSectionUi.useScrollTag(isFocused, scrollElRef, setScrollViewTag)
  <Bindings.NativeView>
    <ProfileSectionUi.PostFeed
      testID="postsFeed"
      enabled=isFocused
      feed
      scrollElRef
      onHasNew=setHasNew
      onScrolledDownChange=setIsScrolledDown
      renderEmptyState=renderPostsEmpty
      headerOffset=headerHeight
      progressViewOffset={ProfileSectionUi.iosNumber(0.)}
      renderEndOfFeed={isVideoFeed ? None : Some(profileEndOfFeed)}
      ignoreFilterFor
      initialNumToRender={shouldUseAdjustedNumToRender ? Some(adjustedInitialNumToRender) : None}
      isVideoFeed
      ref={postFeedRef->Option.getOr(Bindings.ReactRef.Undefined)}
    />
    {isScrolledDown || hasNew
      ? <ProfileSectionUi.LoadLatestBtn
          onPress=onScrollToTop label={l(Lingui.msgTag`Load new posts`)} showIndicator=hasNew
        />
      : React.null}
  </Bindings.NativeView>
})

let make = \"ProfileFeedSection"
