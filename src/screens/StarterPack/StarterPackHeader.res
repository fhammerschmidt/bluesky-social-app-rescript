module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration
module HeaderUi = StarterPackHeaderUi

let joinedCountForPlural = starterPack =>
  Pack.joinedAllTimeCount(starterPack)
  ->Nullable.toOption
  ->Option.filter(Bindings.JsValue.isTruthy)
  ->Option.getOr(0.)

@react.component
let make = (
  ~starterPack: StarterPackQueryContext.pack,
  ~routeParams: StarterPackScreenUi.params,
  ~onOpenShareDialog,
) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let {currentAccount, hasSession} = HeaderUi.useSession()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let setActiveStarterPack = StarterPackLandingUi.useSetActiveStarterPack()
  let {requestSwitchToAccount} = HeaderUi.useLoggedOutViewControls()
  let {captureAction} = HeaderUi.useProgressGuideControls()
  let (isProcessing, setIsProcessing) = Bindings.ReactState.useBoolState(false)
  let record = Pack.record(starterPack)
  let creator = HeaderUi.creatorLink(starterPack)
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let isOwn = creator->Nullable.toOption->Option.map(creator => creator.did) == currentDid
  let joinedAllTimeCount = Pack.joinedAllTimeCount(starterPack)->Nullable.toOption->Option.getOr(0.)
  let ax = PostUi.useAnalytics()
  let navigation = Bindings.ReactNavigation.useNavigation()
  React.useEffect4(() => {
    let onFocus = () =>
      if !hasSession {
        setActiveStarterPack(Some({uri: Pack.uri(starterPack)}))
      }
    let onBeforeRemove = () =>
      if !hasSession {
        setActiveStarterPack(None)
      }
    Bindings.ReactNavigation.addLifecycleListener(navigation, #focus, onFocus)->ignore
    Bindings.ReactNavigation.addLifecycleListener(navigation, #beforeRemove, onBeforeRemove)->ignore
    Some(
      () => {
        Bindings.ReactNavigation.removeLifecycleListener(navigation, #focus, onFocus)
        Bindings.ReactNavigation.removeLifecycleListener(navigation, #beforeRemove, onBeforeRemove)
      },
    )
  }, (hasSession, navigation, setActiveStarterPack, Pack.uri(starterPack)))
  let onFollowAll = () =>
    HeaderUi.followStarterPackMembers(
      () => {
        if Bindings.JsValue.isTruthy(Pack.list(starterPack)) {
          setIsProcessing(true)
          true
        } else {
          false
        }
      },
      () =>
        ListMembersQueries.getAllListMembers(
          appviewClient,
          StarterPackQueries.requiredList(starterPack)->RescriptAtproto.Graph.listUri,
        ),
      members =>
        members
        ->Array.filter(item => {
          let profile = Profile.listItemSubjectProfile(item)
          Some(Profile.did(profile)) != currentDid &&
          !BlockedAndMuted.isBlockedOrBlocking(profile) &&
          !Bindings.JsValue.isTruthy(BlockedAndMuted.isMuted(profile)) &&
          !(
            Profile.viewer(profile)
            ->Nullable.toOption
            ->Option.mapOr(false, viewer => Bindings.JsValue.isTruthy(viewer.following))
          )
        })
        ->Array.map(item => Profile.did(Profile.listItemSubjectProfile(item))),
      dids =>
        HeaderUi.bulkWriteFollows(
          pdsClient,
          appviewClient,
          dids,
          {uri: Pack.uri(starterPack), cid: Pack.cid(starterPack)},
        ),
      error => {
        setIsProcessing(false)
        ProfileListMenuUi.showErrorToast(
          l(Lingui.msgTag`An error occurred while trying to follow all`),
          {kind: #error},
        )
        StarterPackScreenUi.logError(
          "Failed to get list members for Starter Pack",
          {safeMessage: error},
        )
      },
      error => {
        setIsProcessing(false)
        ProfileListMenuUi.showErrorToast(
          l(Lingui.msgTag`An error occurred while trying to follow all`),
          {kind: #error},
        )
        StarterPackScreenUi.logError("Failed to follow all accounts", {safeMessage: error})
      },
      (dids, followUris) => {
        setIsProcessing(false)
        HeaderUi.batchedUpdates(() => {
          dids->Array.forEach(did =>
            StepSuggestedAccounts.updateProfileShadow(
              queryClient,
              did,
              {followingUri: followUris->Map.get(did)},
            )
          )
        })
        ProfileListMenuUi.showToast(l(Lingui.msgTag`All accounts have been followed!`))
        captureAction(#follow, Array.length(dids))
        PostUi.metric(
          ax,
          "starterPack:followAll",
          dict{
            "logContext": Bindings.JsValue.toUnknown("StarterPackProfilesList"),
            "starterPack": Bindings.JsValue.toUnknown(Pack.uri(starterPack)),
            "count": Bindings.JsValue.toUnknown(Array.length(dids)),
          },
        )
      },
    )
  switch LexiconBindings.asType(LexiconBindings.starterPack, record) {
  | Nullable.Value(record) =>
    let richText = switch record.description {
    | Nullable.Value(description) if Bindings.JsValue.isTruthy(description) =>
      Some(Bindings.RichText.make({text: description, facets: HeaderUi.descriptionFacets(record)}))
    | _ => None
    }
    <>
      <ProfileSubpageHeader
        isLoading=false
        href={HeaderUi.makeProfileLink(creator)}
        title={Nullable.make(record.name)}
        isOwner={Nullable.make(isOwn)}
        avatar=Nullable.undefined
        creator
        purpose={Nullable.make("app.bsky.graph.defs#referencelist")}
        avatarType=#"starter-pack"
      >
        {hasSession
          ? <Bindings.NativeView style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
              {isOwn
                ? <HeaderUi.Button
                    label={l(Lingui.msgTag`Share this Starter Pack`)}
                    hitSlop=Ui.hitSlop20
                    variant=#solid
                    color=#primary
                    size=#small
                    onPress=onOpenShareDialog
                  >
                    <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Share`)}</BadgeUi.ButtonText>
                  </HeaderUi.Button>
                : <HeaderUi.Button
                    label={l(Lingui.msgTag`Follow all`)}
                    variant=#solid
                    color=#primary
                    size=#small
                    disabled=isProcessing
                    onPress=onFollowAll
                    style={Style.Array([Ui.flexRow, Ui.gapXs, Ui.alignCenter])}
                  >
                    <BadgeUi.ButtonText>
                      {Lingui.trans(Lingui.msgTag`Follow all`)}
                    </BadgeUi.ButtonText>
                    {isProcessing
                      ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
                      : Bindings.ReactElements.falseNode}
                  </HeaderUi.Button>}
              <StarterPackOverflowMenu routeParams starterPack onOpenShareDialog />
            </Bindings.NativeView>
          : React.null}
      </ProfileSubpageHeader>
      {!hasSession || Option.isSome(richText) || joinedAllTimeCount >= 25.
        ? <Bindings.NativeView style={Style.Array([Ui.pxLg, Ui.ptMd, Ui.pbSm, Ui.gapMd])}>
            {switch richText {
            | Some(value) => <ProfileListMenuUi.RichText value style={Style.Array([Ui.textMd])} />
            | None => React.null
            }}
            {!hasSession
              ? <HeaderUi.Button
                  label={l(Lingui.msgTag`Join Bluesky`)}
                  onPress={() => {
                    setActiveStarterPack(Some({uri: Pack.uri(starterPack)}))
                    requestSwitchToAccount({requestedAccount: #new})
                  }}
                  color=#primary
                  size=#large
                >
                  <BadgeUi.StyledButtonText style={Style.Array([Ui.textLg])}>
                    {Lingui.trans(Lingui.msgTag`Join Bluesky`)}
                  </BadgeUi.StyledButtonText>
                </HeaderUi.Button>
              : React.null}
            {joinedAllTimeCount >= 25.
              ? <Bindings.NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs])}>
                  {React.jsx(
                    SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
                    dict{
                      "width": Bindings.JsValue.toUnknown(16),
                      "style": Bindings.JsValue.toUnknown(
                        dict{"color": Ui.color(t.atoms.text_contrast_medium)},
                      ),
                    },
                  )}
                  <Ui.Text
                    style={Style.Array([
                      Ui.fontSemiBold,
                      Ui.textSm,
                      Style.Object(t.atoms.text_contrast_medium),
                    ])}
                  >
                    {Lingui.trans(
                      Lingui.msg({
                        message: `${Lingui.pluralOtherText(
                            joinedCountForPlural(starterPack),
                            {other: "# people have"},
                          )} joined Bluesky via this Starter Pack!`,
                        comment: "Number of users (always at least 25) who have joined Bluesky using a specific Starter Pack",
                      }),
                    )}
                  </Ui.Text>
                </Bindings.NativeView>
              : React.null}
          </Bindings.NativeView>
        : React.null}
    </>
  | _ => React.null
  }
}

let \"StarterPackHeader" = make
