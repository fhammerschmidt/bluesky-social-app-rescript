module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module Pack = RescriptAtproto.StarterPackView
module ScreenUi = StarterPackScreenUi

module InvalidStarterPack = {
  @react.component
  let make = (~rkey) => {
    let l = Lingui.useLingui().translate
    let t = Ui.useTheme()
    let navigation = Bindings.ReactNavigation.useNavigation()
    let {gtMobile} = Ui.useBreakpoints()
    let (isProcessing, setIsProcessing) = Bindings.ReactState.useBoolState(false)
    let goBack = () =>
      if Bindings.ReactNavigation.canGoBack(navigation) {
        Bindings.ReactNavigation.goBack(navigation)
      } else {
        Bindings.ReactNavigation.dispatch(
          navigation,
          ScreenUi.getHomeNavigationAction(Bindings.ReactNavigation.getState(navigation), #replace),
        )
      }
    let {mutate: deleteStarterPack} = StarterPackQueries.useDeleteStarterPackMutation({
      onSuccess: () => {
        setIsProcessing(false)
        goBack()
      },
      onError: error => {
        setIsProcessing(false)
        ScreenUi.logError("Failed to delete invalid Starter Pack", {safeMessage: error})
        ProfileListMenuUi.showErrorToast(
          l(Lingui.msgTag`Failed to delete Starter Pack`),
          {kind: #error},
        )
      },
    })
    let buttonStyle = Style.Array([
      Ui.roundedSm,
      Ui.overflowHidden,
      Style.Object(dict{"paddingVertical": Bindings.JsValue.toUnknown(10)}),
    ])
    let width = value =>
      gtMobile
        ? Style.Object(dict{"width": Bindings.JsValue.toUnknown(value)})
        : Style.Array([Ui.wFull, Ui.pxLg])
    <ProfileListScreenUi.Content centerContent=true>
      <Bindings.NativeView style={Style.Array([Ui.py4xl, Ui.pxXl, Ui.alignCenter, Ui.gap5xl])}>
        <Bindings.NativeView style={Style.Array([Ui.wFull, Ui.alignCenter, Ui.gapLg])}>
          <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.text3xl])}>
            {Lingui.trans(Lingui.msgTag`Starter Pack is invalid`)}
          </Ui.Text>
          <Ui.Text
            style={Style.Array([
              Ui.textMd,
              Ui.textCenter,
              Style.Object(t.atoms.text_contrast_high),
              Style.Object(dict{"lineHeight": Bindings.JsValue.toUnknown(1.4)}),
              width(450.),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`The Starter Pack that you are trying to view is invalid. You may delete this Starter Pack instead.`,
            )}
          </Ui.Text>
        </Bindings.NativeView>
        <Bindings.NativeView style={Style.Array([Ui.gapMd, width(350.)])}>
          <ScreenUi.Button
            variant=#solid
            color=#primary
            label={l(Lingui.msgTag`Delete Starter Pack`)}
            size=#large
            style=buttonStyle
            disabled=isProcessing
            onPress={() => {
              setIsProcessing(true)
              deleteStarterPack({rkey: rkey})
            }}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Delete`)}</BadgeUi.ButtonText>
            {isProcessing
              ? <ScreenUi.Loader size=#xs color="white" />
              : Bindings.ReactElements.falseNode}
          </ScreenUi.Button>
          <ScreenUi.Button
            variant=#solid
            color=#secondary
            label={l(Lingui.msgTag`Return to previous page`)}
            size=#large
            style=buttonStyle
            disabled=isProcessing
            onPress=goBack
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Go Back`)}</BadgeUi.ButtonText>
          </ScreenUi.Button>
        </Bindings.NativeView>
      </Bindings.NativeView>
    </ProfileListScreenUi.Content>
  }
}

module Loaded = {
  @react.component
  let make = (
    ~starterPack: StarterPackQueryContext.pack,
    ~routeParams: ScreenUi.params,
    ~moderationOpts,
  ) => {
    let showPeopleTab = Bindings.JsValue.isTruthy(Pack.list(starterPack))
    let showFeedsTab =
      Pack.feeds(starterPack)
      ->Nullable.toOption
      ->Option.mapOr(false, feeds => Array.length(feeds) > 0)
    let showPostsTab = Bindings.JsValue.isTruthy(Pack.list(starterPack))
    let l = Lingui.useLingui().translate
    let ax = PostUi.useAnalytics()
    let tabs = [
      ...showPeopleTab ? [l(Lingui.msgTag`People`)] : [],
      ...showFeedsTab ? [l(Lingui.msgTag`Feeds`)] : [],
      ...showPostsTab ? [l(Lingui.msgTag`Posts`)] : [],
    ]
    let qrCodeDialogControl = BadgeUi.useDialogControl()
    let shareDialogControl = BadgeUi.useDialogControl()
    let shortenLink = ScreenUi.useShortenLink()
    let (link, setLink) = Bindings.ReactState.useEmptyStringState()
    let (imageLoaded, setImageLoaded) = Bindings.ReactState.useBoolState(false)
    React.useEffect2(() => {
      PostUi.metric(
        ax,
        "starterPack:opened",
        dict{"starterPack": Bindings.JsValue.toUnknown(Pack.uri(starterPack))},
      )
      None
    }, (ax, Pack.uri(starterPack)))
    let onOpenShareDialog = React.useCallback3(() => {
      let rkey = Pack.uri(starterPack)->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkey
      shortenLink(
        ScreenUi.makeStarterPackLink(
          Bindings.ProfileModeration.did(Pack.creator(starterPack)),
          rkey,
        ),
      )
      ->Bindings.JsPromise.thenDo(res => setLink(Some(res.url)))
      ->ignore
      Bindings.ExpoImage.prefetchOne(StarterPackCardUi.getStarterPackOgCard(starterPack))
      ->Bindings.JsPromise.thenDo(_ => setImageLoaded(true))
      ->Bindings.JsPromise.catchRaw(_ => setImageLoaded(true))
      ->ignore
      BadgeUi.openDialog(shareDialogControl)
    }, (shareDialogControl, shortenLink, starterPack))
    React.useEffect3(() => {
      if Bindings.JsValue.isTruthy(routeParams.isNew) {
        onOpenShareDialog()
      }
      None
    }, (onOpenShareDialog, routeParams.isNew, shareDialogControl))
    <>
      {React.jsx(
        ScreenUi.pager,
        {
          items: tabs,
          isHeaderReady: true,
          renderHeader: () => <ScreenUi.Header starterPack routeParams onOpenShareDialog />,
          children: [
            showPeopleTab
              ? Null.make(({ProfileListScreenUi.headerHeight: headerHeight, scrollElRef, _}) =>
                  <ProfilesList
                    listUri={StarterPackQueries.requiredList(
                      starterPack,
                    )->RescriptAtproto.Graph.listUri}
                    headerHeight
                    scrollElRef
                    moderationOpts
                  />
                )
              : Null.null,
            showFeedsTab
              ? Null.make(({ProfileListScreenUi.headerHeight: headerHeight, scrollElRef, _}) =>
                  <FeedsList feeds={Pack.requiredFeeds(starterPack)} headerHeight scrollElRef />
                )
              : Null.null,
            showPostsTab
              ? Null.make(({ProfileListScreenUi.headerHeight: headerHeight, scrollElRef, _}) =>
                  <PostsList
                    listUri={StarterPackQueries.requiredList(
                      starterPack,
                    )->RescriptAtproto.Graph.listUri}
                    headerHeight
                    scrollElRef
                  />
                )
              : Null.null,
          ],
        },
      )}
      <QrCodeDialog control=qrCodeDialogControl starterPack ?link />
      <ShareDialog
        control=shareDialogControl qrDialogControl=qrCodeDialogControl starterPack ?link imageLoaded
      />
    </>
  }
}

module Inner = {
  @react.component
  let make = (~routeParams: ScreenUi.params) => {
    let {name, rkey} = routeParams
    let l = Lingui.useLingui().translate
    let {currentAccount} = StarterPackCardUi.useSession()
    let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
    let moderationOpts = ListQueryContext.useModerationOpts()
    let {
      data: did,
      isLoading: isLoadingDid,
      isError: isErrorDid,
    } = ProfileScreenUi.useResolveDidQuery(name)
    let {
      data: starterPack,
      isLoading: isLoadingStarterPack,
      isError: isErrorStarterPack,
    } = StarterPackQueries.useStarterPackQuery({uri: None, did, rkey: Some(rkey)})
    let isOwn = pack =>
      Pack.optionalCreator(pack)->Nullable.toOption->Option.map(Bindings.ProfileModeration.did) ==
        currentDid
    let isValid = switch starterPack {
    | Nullable.Value(pack) =>
      (Bindings.JsValue.isTruthy(Pack.list(pack)) || isOwn(pack)) &&
      ScreenUi.isTrustedView(pack) &&
      LexiconBindings.matches(LexiconBindings.starterPack, Pack.record(pack))
    | _ => false
    }
    switch (did, starterPack, moderationOpts) {
    | (Some(did), Nullable.Value(pack), Nullable.Value(opts))
      if Bindings.JsValue.isTruthy(did) && isValid =>
      if (
        !Bindings.JsValue.isTruthy(Pack.list(pack)) &&
        Some(Bindings.ProfileModeration.did(Pack.creator(pack))) == currentDid
      ) {
        <InvalidStarterPack rkey />
      } else {
        <Loaded starterPack=pack routeParams moderationOpts=opts />
      }
    | _ =>
      <Lists.Placeholder
        isLoading={isLoadingDid ||
        isLoadingStarterPack ||
        !Bindings.JsValue.isTruthy(moderationOpts)}
        isError={isErrorDid || isErrorStarterPack || !isValid}
        errorMessage={Nullable.make(l(Lingui.msgTag`That Starter Pack could not be found.`))}
        emptyMessage={Nullable.make(l(Lingui.msgTag`That Starter Pack could not be found.`))}
      />
    }
  }
}

type route<'params> = {params: 'params}

module Main = {
  @react.component
  let make = (~route: route<ScreenUi.params>) =>
    <ScreenUi.Screen>
      <Inner routeParams={route.params} />
    </ScreenUi.Screen>
}

module Short = {
  @react.component
  let make = (~route: route<ScreenUi.codeParams>) => {
    let l = Lingui.useLingui().translate
    let {data, isLoading, isError} = ScreenUi.useResolvedStarterPackShortLink({
      code: route.params.code,
    })
    <ScreenUi.Screen>
      {switch data {
      | Nullable.Value(routeParams) if !isLoading && !isError => <Inner routeParams />
      | _ =>
        <Lists.Placeholder
          isLoading
          isError
          errorMessage={Nullable.make(l(Lingui.msgTag`That Starter Pack could not be found.`))}
          emptyMessage={Nullable.make(l(Lingui.msgTag`That Starter Pack could not be found.`))}
        />
      }}
    </ScreenUi.Screen>
  }
}

let \"StarterPackScreen" = Main.make
let \"StarterPackScreenShort" = Short.make
let \"StarterPackScreenInner" = Inner.make
