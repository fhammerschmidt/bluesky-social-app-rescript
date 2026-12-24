module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph

type routeParams = {name: string, rkey: string}
type route = {params: routeParams}
type props = {route: route}

type loadedProps = {
  route: route,
  uri: string,
  list: Graph.listView,
  moderationOpts: Bindings.ProfileModeration.options,
  preferences: ProfileListScreenUi.preferences,
}

let scrollSectionToTop = (ref: React.ref<Null.t<ProfileSectionUi.sectionRef>>) =>
  switch ref.current {
  | Null.Value(section) => section.scrollToTop()
  | Null => ()
  }

let loaded = React.component(({route, uri, list, moderationOpts, preferences}: loadedProps) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let {openComposer} = ProfileListScreenUi.useOpenComposer()
  let {currentAccount} = StarterPackCardUi.useSession()
  let {rkey} = route.params
  let feedSectionRef = React.useRef(Null.null)
  let aboutSectionRef = React.useRef(Null.null)
  let isCurateList = Graph.listPurpose(list) == "app.bsky.graph.defs#curatelist"
  let isScreenFocused = Bindings.ReactNavigation.useIsFocused()
  // The original optional findIndex comparison is true when labels are absent.
  let isHidden = switch Graph.listLabels(list) {
  | Nullable.Value(labels) => labels->Array.findIndex(label => label.Graph.value == "!hide") != -1
  | _ => true
  }
  let isOwner = switch currentAccount {
  | Nullable.Value(account) => account.did == list->Graph.listCreator->Graph.creatorDid
  | _ => false
  }
  let scrollElRef: ProfileSectionUi.listRef = Bindings.Reanimated.useAnimatedNodeRef()
  let addUserDialogControl = BadgeUi.useDialogControl()
  let sectionTitlesCurate = [l(Lingui.msgTag`Posts`), l(Lingui.msgTag`People`)]
  // modlist only
  let (headerHeight, setHeaderHeight) = Bindings.ReactState.useNullFloatState(Null.null)
  let moderation = React.useMemo2(
    () => Bindings.ProfileModeration.moderateUserList(list, moderationOpts),
    (list, moderationOpts),
  )
  ProfileListScreenUi.useSetTitle(isHidden ? l(Lingui.msgTag`List Hidden`) : list->Graph.listName)
  let onChangeMembers = React.useCallback3((_, _) => {
    if isCurateList {
      ProfileSectionUi.truncateAndInvalidate(
        queryClient,
        ProfileSectionUi.feedKey("list|" ++ Graph.listUri(list)),
      )->ignore
    }
  }, (isCurateList, queryClient, list))
  let onCurrentPageSelected = React.useCallback1(index =>
    if index == 0 {
      scrollSectionToTop(feedSectionRef)
    } else if index == 1 {
      scrollSectionToTop(aboutSectionRef)
    }
  , [feedSectionRef])
  let renderHeader = React.useCallback3(
    () => <ProfileListScreenUi.Header rkey list preferences />,
    (rkey, list, preferences),
  )
  let onCompose = React.useCallback1(() => openComposer({logContext: #Fab}), [openComposer])
  let renderFab = () =>
    <ProfileListScreenUi.Fab
      testID="composeFAB"
      onPress=onCompose
      icon={React.jsx(
        SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
        dict{
          "size": Bindings.JsValue.toUnknown("lg"),
          "fill": Bindings.JsValue.toUnknown(t.palette->RescriptUi.white),
        },
      )}
      accessibilityRole=#button
      accessibilityLabel={l(Lingui.msgTag`New post`)}
      accessibilityHint=""
    />
  <ProfileListScreenUi.HiderOuter
    modui={moderation->Bindings.ProfileModeration.ui("contentView")} allowOverride=isOwner
  >
    <LiveViewerUi.Hider.Mask>
      <ProfileListScreenUi.ListHiddenScreen list preferences />
    </LiveViewerUi.Hider.Mask>
    <LiveViewerUi.Hider.Content>
      {isCurateList
        ? <Bindings.NativeView style={Style.Array([ProfileListScreenUi.utilScreenOuter])}>
            {React.jsxs(
              ProfileListScreenUi.pager,
              {
                items: sectionTitlesCurate,
                isHeaderReady: true,
                renderHeader,
                onCurrentPageSelected,
                children: [
                  ({headerHeight, scrollElRef, isFocused}: ProfileListScreenUi.pagerChild) =>
                    <FeedSection
                      ref=feedSectionRef
                      feed={"list|" ++ uri}
                      scrollElRef
                      headerHeight
                      isFocused={isScreenFocused && isFocused}
                      isOwner
                      onPressAddUser={addUserDialogControl->ConvoUi.openControl}
                    />,
                  ({headerHeight, scrollElRef}: ProfileListScreenUi.pagerChild) =>
                    <AboutSection
                      ref=aboutSectionRef
                      scrollElRef
                      list
                      onPressAddUser={addUserDialogControl->ConvoUi.openControl}
                      headerHeight
                    />,
                ],
              },
            )}
            {renderFab()}
          </Bindings.NativeView>
        : <Bindings.NativeView style={Style.Array([ProfileListScreenUi.utilScreenOuter])}>
            <ProfileListScreenUi.Center
              onLayout={evt => setHeaderHeight(Null.make(evt.nativeEvent.layout.height))}
              style={Style.Array([
                RescriptUi.native(
                  Style.Array([RescriptUi.absolute, RescriptUi.z10, Style.Object(t.atoms.bg)]),
                ),
                RescriptUi.borderB,
                Style.Object(t.atoms.border_contrast_low),
              ])}
            >
              {renderHeader()}
            </ProfileListScreenUi.Center>
            {switch headerHeight {
            | Null.Value(height) =>
              <AboutSection
                list
                scrollElRef
                onPressAddUser={addUserDialogControl->ConvoUi.openControl}
                headerHeight={ProfileListScreenUi.isWeb ? 0. : height}
              />
            | Null => Bindings.ReactElements.falseNode
            }}
            {renderFab()}
          </Bindings.NativeView>}
      <ListAddRemoveUsersDialog control=addUserDialogControl list onChange=onChangeMembers />
    </LiveViewerUi.Hider.Content>
  </ProfileListScreenUi.HiderOuter>
})

let errorView = error => <>
  <LayoutHeaderUi.Outer>
    <LayoutHeaderUi.BackButton />
    <LayoutHeaderUi.Content>
      <LayoutHeaderUi.TitleText>
        {Lingui.trans(Lingui.msgTag`Could not load list`)}
      </LayoutHeaderUi.TitleText>
    </LayoutHeaderUi.Content>
    <LayoutHeaderUi.Slot />
  </LayoutHeaderUi.Outer>
  <ProfileListScreenUi.Content centerContent=true>
    <ErrorScreen error />
  </ProfileListScreenUi.Content>
</>

let inner = React.component(({route}: props) => {
  let l = Lingui.useLingui().translate
  let {name: handleOrDid, rkey} = route.params
  let {data: resolvedUri, error: resolveError} = ProfileListUi.useResolveUriQuery(
    RescriptAtproto.AtUri.makeRecord(handleOrDid, "app.bsky.graph.list", rkey)
    ->RescriptAtproto.AtUri.toString
    ->RescriptAtproto.AtUri.uriStringToString,
  )
  let {data: preferences} = ProfileListScreenUi.usePreferencesQuery()
  let {data: list, error: listError} = ProfileListScreenUi.useListQuery(
    resolvedUri->Nullable.toOption->Option.map(value => value.ProfileListUi.uri),
  )
  let moderationOpts = PostUi.useModerationOpts()
  if Bindings.JsValue.isTruthy(resolveError) {
    errorView(
      React.string(
        l(
          Lingui.msgTag`We're sorry, but we were unable to resolve this list. If this persists, please contact the list creator, @${Text(
            handleOrDid,
          )}.`,
        ),
      ),
    )
  } else if Bindings.JsValue.isTruthy(listError) {
    switch listError {
    | Nullable.Value(error) => errorView(React.string(ProfileListScreenUi.cleanError(error)))
    | _ => React.null
    }
  } else {
    switch (resolvedUri, list, moderationOpts, preferences) {
    | (Nullable.Value(resolvedUri), Value(list), Value(moderationOpts), Value(preferences)) =>
      React.jsx(loaded, {route, uri: resolvedUri.uri, list, moderationOpts, preferences})
    | _ =>
      <>
        <LayoutHeaderUi.Outer>
          <LayoutHeaderUi.BackButton />
          <LayoutHeaderUi.Content />
          <LayoutHeaderUi.Slot />
        </LayoutHeaderUi.Outer>
        <ProfileListScreenUi.Content
          centerContent=true
          contentContainerStyle={ProfileListScreenUi.platform({
            "web": Style.Array([ProfileListScreenUi.mxAuto]),
            "native": Style.Array([RescriptUi.alignCenter]),
          })}
        >
          <ProfileListScreenUi.Loader size=#"2xl" />
        </ProfileListScreenUi.Content>
      </>
    }
  }
})

let \"ProfileListScreen" = React.component((props: props) =>
  <LayoutHeaderUi.Screen testID="profileListScreen">
    {React.jsx(inner, props)}
  </LayoutHeaderUi.Screen>
)

let make = \"ProfileListScreen"
