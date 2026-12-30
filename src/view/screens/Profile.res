module Ui = RescriptUi
module Style = NativeStyle

@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"

type params = {name: string, tab?: string, hideBackButton?: bool}
type route = {params: params}
type props = {route: route}

module ErrorScreen = {
  type props = {
    testID: string,
    title: string,
    message: string,
    onPressTryAgain: unit => unit,
    showHeader: bool,
  }

  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

type phase =
  | Loading
  | Failed({title: string, error: unknown})
  | Ready({profile: ProfileModeration.view, moderationOpts: ProfileModeration.options})
  | Unavailable

module Inner = {
  @react.componentWithProps
  let make = ({route}: props) => {
    let {translate} = Lingui.useLingui()
    let {currentAccount} = SessionContexts.useSession()
    let queryClient = ReactQuery.useQueryClient()
    let {name: routeName, ?tab, ?hideBackButton} = route.params
    let name =
      routeName === "me" ? currentAccount->Option.map(account => account.did) : Some(routeName)
    let moderationOpts = ModerationOptions.useModerationOpts()
    let resolve = ResolveUri.useResolveDidQuery(Nullable.fromOption(name))
    let resolvedDid = resolve.data->Nullable.toOption
    let resolveError = resolve.error
    let refetchDid = resolve.refetch
    let query = ProfileQueries.useProfileQuery({did: resolvedDid})
    let profile = ReactQuery.fullData(query)
    let profileError = ReactQuery.fullErrorObserved(query)
    let refetchProfile = ReactQuery.fullRefetchObserved(query)
    let isPlaceholderProfile = ReactQuery.fullPlaceholderObserved(query)
    let onPressTryAgain = React.useCallback3(() => {
      if JsValue.isTruthy(resolveError) {
        refetchDid()->ignore
      } else {
        refetchProfile()->ignore
      }
    }, (resolveError, refetchDid, refetchProfile))
    React.useEffect2(() => {
      if JsValue.isTruthy(resolveError) && name === Some("lulaoficial.bsky.social") {
        Console.log("Applying redirect to lula.com.br")
        Navigation.navigate({name: "Profile", params: {name: "lula.com.br"}})->ignore
      }
      None
    }, (name, resolveError))
    let blockedBy =
      profile
      ->Option.flatMap(profile => ProfileModeration.viewer(profile)->Nullable.toOption)
      ->Option.map(ProfileModeration.blockedBy)
      ->Option.getOr(Nullable.undefined)
    React.useEffect3(() => {
      if JsValue.isTruthy(blockedBy) {
        resolvedDid->Option.forEach(did =>
          LegacyPostFeedQuery.resetProfilePostsQueries(queryClient, did, None)
        )
      }
      None
    }, (queryClient, blockedBy, resolvedDid))
    // A disabled dependent query is pending too, until a DID actually exists.
    let phase = if (
      resolve.isPending || (JsValue.isTruthy(resolvedDid) && ReactQuery.fullPendingObserved(query))
    ) {
      Loading
    } else if JsValue.isTruthy(resolveError) || JsValue.isTruthy(profileError) {
      Failed({
        title: JsValue.isTruthy(profileError)
          ? translate(Lingui.msgTag`Not Found`)
          : translate(Lingui.msgTag`Oops!`),
        error: Nullable.getUnsafe(JsValue.isTruthy(resolveError) ? resolveError : profileError),
      })
    } else {
      switch (profile, moderationOpts) {
      | (Some(profile), Some(moderationOpts)) => Ready({profile, moderationOpts})
      | _ => Unavailable
      }
    }
    switch phase {
    | Loading =>
      <Layout.ContentView>
        <Header.Loading />
      </Layout.ContentView>
    | Failed({title, error}) =>
      <NativeSafeArea style={Style.Array([Ui.flex1])}>
        <ErrorScreen
          testID="profileErrorScreen"
          title
          message={cleanError(error)}
          onPressTryAgain
          showHeader=true
        />
      </NativeSafeArea>
    | Ready({profile, moderationOpts}) =>
      let did = ProfileModeration.did(profile)
      let key = switch tab {
      | Some(tab) => did ++ "-" ++ tab ++ "-" ++ Bool.toString(isPlaceholderProfile)
      | None => did
      }
      <ProfileScreenLoaded
        key
        profile
        moderationOpts
        isPlaceholderProfile
        hideBackButton={hideBackButton->Option.getOr(false)}
        ?tab
      />
    | Unavailable =>
      <NativeSafeArea style={Style.Array([Ui.flex1])}>
        <ErrorScreen
          testID="profileErrorScreen"
          title="Oops!"
          message="Something went wrong and we're not sure what."
          onPressTryAgain
          showHeader=true
        />
      </NativeSafeArea>
    }
  }
}

@react.componentWithProps
let make = ({route}: props) => {
  let theme = Ui.useTheme()
  let {gtMobile} = Ui.useBreakpoints()
  let {top: topInset} = NativeSafeArea.useInsets()
  let coverHeight = ProfileHeaderLayout.getProfileBannerSafeAreaCoverHeight({gtMobile, topInset})
  <Layout.ScreenView testID="profileScreen" style={Style.Array([Ui.pt0])}>
    <Inner route />
    {coverHeight > 0.
      ? <Layout.CenterView
          pointerEvents=#none
          style={Style.Array([
            Ui.absolute,
            Ui.top0,
            Ui.z50,
            Style.Object(
              dict{
                "height": JsValue.toUnknown(coverHeight),
                "alignSelf": JsValue.toUnknown("center"),
              },
            ),
            Style.Object(theme.atoms.bg),
          ])}
        />
      : ReactElements.falseNode}
  </Layout.ScreenView>
}

let \"ProfileScreen" = make
