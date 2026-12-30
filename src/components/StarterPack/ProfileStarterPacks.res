module Style = NativeStyle

module CreateAnother = {
  let make = React.component((_: ProfileStarterPacksUi.noProps) => {
    let l = Lingui.useLingui().translate
    let t = RescriptUi.useTheme()
    let navigation = ReactNavigation.useNavigation()
    <NativeView
      style={Style.Array([
        RescriptUi.prMd,
        RescriptUi.ptLg,
        RescriptUi.gapLg,
        RescriptUi.borderT,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <ProfileStarterPacksUi.Button
        label={l(Lingui.msgTag`Create a Starter Pack`)}
        variant=#solid
        color=#secondary
        size=#small
        style={Style.Array([RescriptUi.selfCenter])}
        onPress={() =>
          navigation->CommonRoute.navigate(StarterPackWizard({params: {fromDialog: ?None}}))}
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Create another`)}</BadgeUi.ButtonText>
        <ProfileStarterPacksUi.ButtonIcon
          icon={SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded"} position=#right
        />
      </ProfileStarterPacksUi.Button>
    </NativeView>
  })
}

module Empty = {
  @react.component
  let make = () => {
    let l = Lingui.useLingui().translate
    let navigation = ReactNavigation.useNavigation()
    let confirmDialogControl = BadgeUi.useDialogControl()
    let followersDialogControl = BadgeUi.useDialogControl()
    let errorDialogControl = BadgeUi.useDialogControl()
    let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
    let (isGenerating, setIsGenerating) = ReactState.useBoolState(false)
    let {mutate: generateStarterPack} = GenerateStarterPack.useGenerateStarterPackMutation({
      onSuccess: ({uri}) => {
        switch StarterPack.parseStarterPackUri(
          Nullable.make(RescriptAtproto.AtUri.uriStringToString(uri)),
        ) {
        | Null.Value(parsed) => navigation->ReactNavigation.push("StarterPack", parsed)
        | _ => ()
        }
        setIsGenerating(false)
      },
      onError: e => {
        ProfileListMenuUi.logSafeError(
          "Failed to generate Starter Pack",
          {safeMessage: JsValue.toUnknown(e)},
        )
        setIsGenerating(false)
        if JsError.message(e)->String.includes("NOT_ENOUGH_FOLLOWERS") {
          BadgeUi.openDialog(followersDialogControl)
        } else {
          BadgeUi.openDialog(errorDialogControl)
        }
      },
    })
    let generate = () => {
      setIsGenerating(true)
      generateStarterPack()
    }
    let openConfirmDialog = React.useCallback1(
      () => BadgeUi.openDialog(confirmDialogControl),
      [confirmDialogControl],
    )
    let wrappedOpenConfirmDialog = requireEmailVerification(
      openConfirmDialog,
      ~config={
        instructions: [
          React.jsxKeyed(
            Lingui.transComponent,
            Lingui.msgTag`Before creating a Starter Pack, you must first verify your email.`,
            ~key="confirm",
            (),
          ),
        ],
      },
    )
    let navToWizard = React.useCallback1(
      () => navigation->CommonRoute.navigate(StarterPackWizard({params: {fromDialog: ?None}})),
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
    let white = Style.Object(dict{"color": JsValue.toUnknown("white")})
    <ProfileStarterPacksUi.Gradient
      style={Style.Array([
        RescriptUi.pxLg,
        RescriptUi.pyLg,
        RescriptUi.justifyBetween,
        RescriptUi.gapLg,
        RescriptUi.shadowLg,
        Style.Object(dict{"marginTop": JsValue.toUnknown(RescriptUi.borderWidth)}),
      ])}
    >
      <NativeView style={Style.Array([RescriptUi.gapXs])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textLg, white])}>
          {Lingui.trans(Lingui.msgTag`You haven't created a Starter Pack yet!`)}
        </RescriptUi.Text>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, white])}>
          {Lingui.trans(
            Lingui.msgTag`Starter Packs let you easily share your favorite feeds and people with your friends.`,
          )}
        </RescriptUi.Text>
      </NativeView>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.gapMd,
          Style.Object(dict{"marginLeft": JsValue.toUnknown("auto")}),
        ])}
      >
        <ProfileStarterPacksUi.Button
          label={l(Lingui.msgTag`Create a Starter Pack for me`)}
          variant=#ghost
          color=#primary
          size=#small
          disabled=isGenerating
          onPress=wrappedOpenConfirmDialog
          style={Style.Object(dict{"backgroundColor": JsValue.toUnknown("transparent")})}
        >
          <BadgeUi.StyledButtonText style=white>
            {Lingui.trans(Lingui.msgTag`Make one for me`)}
          </BadgeUi.StyledButtonText>
          {isGenerating ? <ProfileStarterPacksUi.Loader size=#md /> : ReactElements.falseNode}
        </ProfileStarterPacksUi.Button>
        <ProfileStarterPacksUi.Button
          label={l(Lingui.msgTag`Create a Starter Pack`)}
          variant=#ghost
          color=#primary
          size=#small
          disabled=isGenerating
          onPress=wrappedNavToWizard
          style={Style.Object(
            dict{
              "backgroundColor": JsValue.toUnknown("white"),
              "borderColor": JsValue.toUnknown("white"),
              "width": JsValue.toUnknown(100),
            },
          )}
          hoverStyle={Style.Array([
            Style.Object(dict{"backgroundColor": JsValue.toUnknown("#dfdfdf")}),
          ])}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Create`)}</BadgeUi.ButtonText>
        </ProfileStarterPacksUi.Button>
      </NativeView>
      <DraftUi.Prompt.Outer control=confirmDialogControl>
        <DraftUi.Prompt.Content>
          <DraftUi.Prompt.Title>
            {Lingui.trans(Lingui.msgTag`Generate a Starter Pack`)}
          </DraftUi.Prompt.Title>
          <DraftUi.Prompt.Description>
            {Lingui.trans(
              Lingui.msgTag`Bluesky will choose a set of recommended accounts from people in your network.`,
            )}
          </DraftUi.Prompt.Description>
        </DraftUi.Prompt.Content>
        <DraftUi.Prompt.Actions>
          <DraftUi.Prompt.Action
            color=#primary cta={l(Lingui.msgTag`Choose for me`)} onPress=generate
          />
          <DraftUi.Prompt.Action
            color=#secondary
            cta={l(Lingui.msgTag`Let me choose`)}
            onPress={() =>
              navigation->CommonRoute.navigate(StarterPackWizard({params: {fromDialog: ?None}}))}
          />
        </DraftUi.Prompt.Actions>
      </DraftUi.Prompt.Outer>
      <DraftUi.Prompt.Basic
        control=followersDialogControl
        title={l(Lingui.msgTag`Oops!`)}
        description={l(
          Lingui.msgTag`You must be following at least seven other people to generate a Starter Pack.`,
        )}
        onConfirm={() => ()}
        showCancel=false
      />
      <DraftUi.Prompt.Basic
        control=errorDialogControl
        title={l(Lingui.msgTag`Oops!`)}
        description={l(
          Lingui.msgTag`An error occurred while generating your Starter Pack. Want to try again?`,
        )}
        onConfirm=generate
        confirmButtonCta={l(Lingui.msgTag`Retry`)}
      />
    </ProfileStarterPacksUi.Gradient>
  }
}

type props = {
  ref?: ReactRef.t<ProfileSectionUi.sectionRef>,
  scrollElRef: ProfileSectionUi.listRef,
  did: string,
  headerOffset: float,
  enabled?: bool,
  style?: Style.t,
  testID?: string,
  setScrollViewTag: ProfileSectionUi.tagSetter,
  isMe: bool,
  emptyStateMessage?: Nullable.t<string>,
  emptyStateButton?: ProfileSectionUi.emptyStateButton,
  emptyStateIcon?: EmptyState.icon,
}

let keyExtractor = RescriptAtproto.StarterPackView.uri

let \"ProfileStarterPacks" = React.component((
  {
    ?ref,
    scrollElRef,
    did,
    headerOffset,
    ?enabled,
    ?style,
    ?testID,
    setScrollViewTag,
    isMe,
    ?emptyStateMessage,
    ?emptyStateButton,
    ?emptyStateIcon,
  }: props,
) => {
  let emptyStateMessage = emptyStateMessage->Option.getOr(Nullable.undefined)
  let t = RescriptUi.useTheme()
  let bottomBarOffset = ProfileStarterPacksUi.useBottomBarOffset(100.0)
  let {height} = NativeDimensions.useWindowDimensions()
  let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
  let {
    data,
    refetch,
    isError,
    hasNextPage,
    isFetchingNextPage,
    fetchNextPage,
  } = ActorStarterPacksQueries.useActorStarterPacksQuery({did: Some(did), enabled})
  let {isTabletOrDesktop} = ProfileStarterPacksUi.useWebMediaQueries()
  let items = switch data {
  | Nullable.Value(data) => Some(data.pages->Array.flatMap(page => page.starterPacks))
  | _ => None
  }
  let l = Lingui.useLingui().translate
  let emptyComponent = React.useCallback4((_: FeedCardSkeleton.props) =>
    if (
      JsValue.isTruthy(emptyStateMessage) ||
      JsValue.isTruthy(emptyStateButton) ||
      JsValue.isTruthy(emptyStateIcon)
    ) {
      <NativeView
        style={Style.Array([RescriptUi.pxLg, RescriptUi.alignCenter, RescriptUi.justifyCenter])}
      >
        <EmptyState
          icon=?{emptyStateIcon->Option.map(Null.make)}
          iconSize=#"3xl"
          message={switch emptyStateMessage {
          | Nullable.Value(message) => message
          | _ =>
            l(
              Lingui.msgTag`Starter Packs let you share your favorite feeds and people with your friends.`,
            )
          }}
          button=?emptyStateButton
        />
      </NativeView>
    } else {
      <Empty />
    }
  , (l, emptyStateMessage, emptyStateButton, emptyStateIcon))
  ReactState.useImperativeHandleEveryRenderRef(ref->Option.getOr(ReactRef.Undefined), () => {
    ProfileSectionUi.scrollToTop: () => (),
  })
  let onRefresh = React.useCallback2(
    () => ProfileListUi.refreshList(refetch, setIsPTRing, "Failed to refresh Starter Packs"),
    (refetch, setIsPTRing),
  )
  let onEndReached = React.useCallback4(
    () =>
      ProfileListUi.loadNextPage(
        fetchNextPage,
        isFetchingNextPage || !hasNextPage || isError,
        "Failed to load more Starter Packs",
      ),
    (isFetchingNextPage, hasNextPage, isError, fetchNextPage),
  )
  React.useEffect3(() => {
    if AppEnv.isNative && enabled->Option.getOr(false) {
      switch scrollElRef.current {
      | Nullable.Value(list) => setScrollViewTag(ListNativeTag.findListNativeTag(Null.make(list)))
      | _ => ()
      }
    }
    None
  }, (enabled, scrollElRef, setScrollViewTag))
  let renderItem = React.useCallback2(({NativeControls.FlatList.item: item, index}) =>
    <NativeView
      style={Style.Array([
        RescriptUi.pLg,
        isTabletOrDesktop || index != 0 ? RescriptUi.borderT : Style.False,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <StarterPackCard starterPack={Nullable.make(item)} />
    </NativeView>
  , (isTabletOrDesktop, t.atoms.border_contrast_low))
  <NativeView ?testID ?style>
    <ProfileStarterPacksUi.List
      testID={testID->Option.flatMap(id => JsValue.isTruthy(id) ? Some(id ++ "-flatlist") : None)}
      ref=scrollElRef
      data=items
      renderItem
      keyExtractor
      refreshing=isPTRing
      headerOffset
      progressViewOffset={ProfileSectionUi.iosNumber(0.0)}
      contentContainerStyle={{minHeight: height + headerOffset, paddingBottom: bottomBarOffset}}
      removeClippedSubviews=true
      desktopFixedHeight=true
      onEndReached={() => onEndReached()->ignore}
      onRefresh={() => onRefresh()->ignore}
      listEmptyComponent={switch data {
      | Nullable.Value(_) => isMe ? Some(React.component(emptyComponent)) : None
      | _ => Some(FeedCardSkeleton.make)
      }}
      listFooterComponent={Nullable.isNullable(data) ||
      items->Option.mapOr(false, items => items->Array.length == 0) ||
      !isMe
        ? None
        : Some(CreateAnother.make)}
    />
  </NativeView>
})

let make = \"ProfileStarterPacks"
