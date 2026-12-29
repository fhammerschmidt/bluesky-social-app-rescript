module Ui = RescriptUi
module Style = NativeStyle
module Tab = ProfileScreenTabPlan

type props = {
  profile: ProfileModeration.view,
  moderationOpts: ProfileModeration.options,
  hideBackButton: bool,
  isPlaceholderProfile: bool,
  tab?: string,
}

external labelerView: ProfileModeration.labeler => UseLabelInfo.labeler = "%identity"

let scrollTop = (reference: React.ref<Null.t<ProfileSectionUi.sectionRef>>) =>
  switch reference.current {
  | Null.Value(section) => section.scrollToTop()
  | Null => ()
  }

let count = (associated, get) =>
  switch associated->Option.flatMap(value => get(value)->Nullable.toOption) {
  | Some(count) if JsValue.isTruthy(count) => count
  | _ => 0.
  }

type styles = {container: Style.t}

let styles = NativeApi.StyleSheet.create({
  container: Style.Object(
    dict{
      "flexDirection": JsValue.toUnknown("column"),
      "height": JsValue.toUnknown("100%"),
      "overflowAnchor": JsValue.toUnknown("none"),
    },
  ),
})

// The root shell action is intentionally unguarded. Profile composition must
// use the same require-email-verification wrapper as the original screen.
type composerControl = {openComposer: ShellComposerState.options => unit}

@module("#/lib/hooks/useOpenComposer")
external useGuardedOpenComposer: unit => composerControl = "useOpenComposer"

@react.componentWithProps
let make = (
  {profile: profileUnshadowed, moderationOpts, hideBackButton, isPlaceholderProfile, ?tab}: props,
) => {
  let theme = Ui.useTheme()
  let {gtMobile} = Ui.useBreakpoints()
  let {height: windowHeight} = NativeDimensions.useWindowDimensions()
  let profile = ProfileShadow.useProfileShadow(profileUnshadowed)
  let {hasSession, currentAccount} = SessionContexts.useSession()
  let {openComposer} = useGuardedOpenComposer()
  let navigation = ReactNavigation.useNavigation()
  let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
  let did = ProfileModeration.did(profile)
  let handle = ProfileModeration.handle(profile)
  let associated = ProfileModeration.associated(profile)
  let hasLabeler = associated->Option.mapOr(false, value => JsValue.isTruthy(value.labeler))
  let labelerQuery = Labeler.useLabelerInfoQuery({did, enabled: hasLabeler})
  let labelerInfo = ReactQuery.fullOptionalData(labelerQuery)
  let labelerError = ReactQuery.fullErrorObserved(labelerQuery)
  let isLabelerLoading = ReactQuery.fullLoadingObserved(labelerQuery)
  let (isRefreshing, setIsRefreshing) = ReactState.useBoolState(false)
  let {translate} = Lingui.useLingui()
  let (scrollViewTag, setScrollViewTag) = ReactState.useNullFloatState(Null.null)
  let postsSectionRef = React.useRef(Null.null)
  let repliesSectionRef = React.useRef(Null.null)
  let mediaSectionRef = React.useRef(Null.null)
  let videosSectionRef = React.useRef(Null.null)
  let likesSectionRef = React.useRef(Null.null)
  let feedsSectionRef = React.useRef(Null.null)
  let listsSectionRef = React.useRef(Null.null)
  let starterPacksSectionRef = React.useRef(Nullable.null)
  let labelsSectionRef = React.useRef(Null.null)
  UseSetTitle.useSetTitle(
    Some(
      DisplayNames.combinedDisplayName({
        handle: Nullable.make(handle),
        displayName: Nullable.fromOption(ProfileModeration.displayName(profile)),
      }),
    ),
  )
  let description = ProfileModeration.description(profile)->Option.getOr("")
  let descriptionState = ProfileDescription.use(description)
  let descriptionRT = ProfileDescription.value(descriptionState).richText
  let showPlaceholder =
    isPlaceholderProfile ||
    switch descriptionState {
    | Pending(_) => true
    | Resolved(_) => false
    }
  let moderation = React.useMemo2(
    () => ProfileModeration.moderate(profile, moderationOpts),
    (profile, moderationOpts),
  )
  let isMe = currentAccount->Option.mapOr(false, account => account.did === did)
  let showReplies = hasSession || tab === Some("replies")
  let showFeeds = isMe || count(associated, ProfileModeration.associatedFeedgens) > 0.
  let starterPackCount = count(associated, ProfileModeration.associatedStarterPacks)
  let showStarterPacks = isMe || starterPackCount > 0.
  let showLists =
    (hasSession || tab === Some("lists")) &&
      (isMe || count(associated, ProfileModeration.associatedLists) - starterPackCount > 0.)
  let tabs = React.useMemo6(
    () => Tab.visible({hasLabeler, showReplies, isMe, showFeeds, showStarterPacks, showLists}),
    (hasLabeler, showReplies, isMe, showFeeds, showStarterPacks, showLists),
  )
  let items = tabs->Array.map(tab => Tab.title(translate, tab))
  let initialPage = Tab.initialPage(tabs, tab)
  let (currentPage, setCurrentPage) = ReactState.useIntState(initialPage)
  let scrollSectionToTop = React.useCallback1(index =>
    switch tabs->Array.get(index) {
    | Some(Tab.Labels) => scrollTop(labelsSectionRef)
    | Some(Lists) => scrollTop(listsSectionRef)
    | Some(Posts) => scrollTop(postsSectionRef)
    | Some(Replies) => scrollTop(repliesSectionRef)
    | Some(Media) => scrollTop(mediaSectionRef)
    | Some(Videos) => scrollTop(videosSectionRef)
    | Some(Likes) => scrollTop(likesSectionRef)
    | Some(Feeds) => scrollTop(feedsSectionRef)
    | Some(StarterPacks) =>
      starterPacksSectionRef.current
      ->Nullable.toOption
      ->Option.forEach(section => section.ProfileSectionUi.scrollToTop())
    | None => ()
    }
  , [tabs])
  ReactNavigation.useFocusEffectOptionalCleanup(
    React.useCallback2(
      () => Some(Events.listenSoftReset(() => scrollSectionToTop(currentPage))),
      (currentPage, scrollSectionToTop),
    ),
  )
  let onPressCompose = () => {
    let mention =
      currentAccount->Option.map(account => account.handle) === Some(handle) ||
        Handles.isInvalidHandle(handle)
        ? None
        : Some(handle)
    openComposer({?mention, logContext: #ProfileFeed})
  }
  let navToWizard = React.useCallback1(
    () => navigation->ReactNavigation.navigateWithParams("StarterPackWizard", dict{}),
    [navigation],
  )
  let wrappedNavToWizard = requireEmailVerification(
    navToWizard,
    ~config={
      instructions: [
        React.jsxKeyed(
          Lingui.transComponent,
          Lingui.msgTag`Before creating a Starter Pack, you must first verify your email.`,
          ~key="nav",
          (),
        ),
      ],
    },
  )
  let postFeedRef = React.useRef(Nullable.null)
  let onRefresh = async () => {
    setIsRefreshing(true)
    await (
      switch postFeedRef.current {
      | Nullable.Value(handle) => handle.ProfileSectionUi.refreshFeed()
      | _ => Promise.resolve()
      }
    )

    setIsRefreshing(false)
  }
  let renderHeader = ({setMinimumHeight}: PagerWithHeader.headerInput) =>
    <ScrollForwarder.ScrollForwarderView
      scrollViewTag={switch scrollViewTag {
      | Null.Value(tag) => Null.make(Float.toInt(tag))
      | Null => Null.null
      }}
      refreshing=isRefreshing
      onRefresh
    >
      <Header
        profile
        labeler=labelerInfo
        descriptionRT={description === "" ? Null.null : Null.make(descriptionRT)}
        moderationOpts
        hideBackButton
        isPlaceholderProfile=showPlaceholder
        setMinimumHeight
      />
    </ScrollForwarder.ScrollForwarderView>
  let composeButton = message =>
    if isMe {
      let label = translate(message)
      Some({
        EmptyStateUi.label,
        text: label,
        onPress: _ => openComposer({logContext: #ProfileFeed}),
        size: #small,
        color: #primary,
      })
    } else {
      None
    }
  let renderTab = tab =>
    ({headerHeight, isFocused, scrollElRef}: PagerWithHeader.childParams) =>
      switch tab {
      | Tab.Labels =>
        <Labels
          ref=labelsSectionRef
          labelerInfo={labelerInfo->Nullable.map(labelerView)}
          labelerError
          isLabelerLoading
          moderationOpts
          scrollElRef
          headerHeight
          isFocused
          setScrollViewTag
        />
      | Lists =>
        <ProfileLists
          ref=listsSectionRef
          did
          scrollElRef
          headerOffset=headerHeight
          enabled=isFocused
          setScrollViewTag
        />
      | Posts =>
        <Feed
          ref=postsSectionRef
          feed={`author|${did}|posts_and_author_threads`}
          headerHeight
          isFocused
          scrollElRef
          ignoreFilterFor=did
          setScrollViewTag
          emptyStateMessage={translate(Lingui.msgTag`No posts yet`)}
          emptyStateButton=?{composeButton(Lingui.msgTag`Write a post`)}
          postFeedRef={ReactRef.Object(postFeedRef)}
        />
      | Replies =>
        <Feed
          ref=repliesSectionRef
          feed={`author|${did}|posts_and_replies_only`}
          headerHeight
          isFocused
          scrollElRef
          ignoreFilterFor=did
          setScrollViewTag
          emptyStateMessage={translate(Lingui.msgTag`No replies yet`)}
          emptyStateIcon={EmptyStateUi.componentIcon(
            SvgIconMessage.\"Message_Stroke1_Corner0_Rounded_Filled",
          )}
        />
      | Media =>
        <Feed
          ref=mediaSectionRef
          feed={`author|${did}|posts_with_media`}
          headerHeight
          isFocused
          scrollElRef
          ignoreFilterFor=did
          setScrollViewTag
          emptyStateMessage={translate(Lingui.msgTag`No media yet`)}
          emptyStateButton=?{composeButton(Lingui.msgTag`Post a photo`)}
          emptyStateIcon={EmptyStateUi.componentIcon(SvgIconImage.\"Image_Stroke1_Corner0_Rounded")}
        />
      | Videos =>
        <Feed
          ref=videosSectionRef
          feed={`author|${did}|posts_with_video`}
          headerHeight
          isFocused
          scrollElRef
          ignoreFilterFor=did
          setScrollViewTag
          emptyStateMessage={translate(Lingui.msgTag`No video posts yet`)}
          emptyStateButton=?{composeButton(Lingui.msgTag`Post a video`)}
          emptyStateIcon={EmptyStateUi.componentIcon(
            SvgIconVideoClip.\"VideoClip_Stroke1_Corner0_Rounded",
          )}
        />
      | Likes =>
        <Feed
          ref=likesSectionRef
          feed={`likes|${did}`}
          headerHeight
          isFocused
          scrollElRef
          ignoreFilterFor=did
          setScrollViewTag
          emptyStateMessage={translate(Lingui.msgTag`No likes yet`)}
          emptyStateIcon={EmptyStateUi.componentIcon(
            SvgIconHeart2.\"Heart2_Stroke1_Corner0_Rounded",
          )}
        />
      | Feeds =>
        <ProfileFeedgens
          ref=feedsSectionRef
          did
          scrollElRef
          headerOffset=headerHeight
          enabled=isFocused
          setScrollViewTag
        />
      | StarterPacks =>
        <ProfileStarterPacks
          ref={ReactRef.Object(starterPacksSectionRef)}
          did
          isMe
          scrollElRef
          headerOffset=headerHeight
          enabled=isFocused
          setScrollViewTag
          emptyStateMessage={Nullable.make(
            isMe
              ? translate(
                  Lingui.msgTag`Starter Packs let you share your favorite feeds and people with your friends.`,
                )
              : translate(Lingui.msgTag`No Starter Packs yet`),
          )}
          emptyStateButton=?{isMe
            ? Some({
                EmptyStateUi.label: translate(Lingui.msgTag`Create a Starter Pack`),
                text: translate(Lingui.msgTag`Create a Starter Pack`),
                onPress: _ => wrappedNavToWizard(),
                color: #primary,
                size: #small,
              })
            : None}
          emptyStateIcon={EmptyStateUi.componentIcon(
            SvgIconCircleAndSquare.\"Circle_And_Square_Stroke1_Corner0_Rounded_Filled",
          )}
        />
      }
  <ScreenHider
    testID="profileView"
    style=styles.container
    screenDescription={translate(Lingui.msgTag`user`)}
    modui={ProfileModeration.ui(moderation, "profileView")}
  >
    <PagerWithHeader
      testID="profilePager"
      initialPage
      isHeaderReady={!showPlaceholder}
      items
      onPageSelected=setCurrentPage
      onCurrentPageSelected=scrollSectionToTop
      renderHeader
      allowHeaderOverScroll=true
      headerOverflowInset=?{gtMobile ? Some(windowHeight) : None}
      children={PagerWithHeader.Multiple(tabs->Array.map(tab => Null.make(renderTab(tab))))}
    />
    {hasSession
      ? <ProfileListScreenUi.Fab
          testID="composeFAB"
          onPress=onPressCompose
          icon={React.jsx(
            SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
            dict{
              "size": JsValue.toUnknown("lg"),
              "fill": JsValue.toUnknown(Ui.white(theme.palette)),
            },
          )}
          accessibilityRole=#button
          accessibilityLabel={translate(Lingui.msgTag`New post`)}
          accessibilityHint=""
        />
      : ReactElements.falseNode}
  </ScreenHider>
}
