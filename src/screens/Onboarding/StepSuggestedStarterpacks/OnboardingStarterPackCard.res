module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

type props = {view: Pack.t<Profile.view>, recId: option<string>, position: int}

let \"StarterPackCard" = React.component(({view, recId, position}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {currentAccount} = ListQueryContext.useSession()
  let {gtPhone} = RescriptUi.useBreakpoints()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let record = Pack.record(view)
  let (isProcessing, setIsProcessing) = Bindings.ReactState.useBoolState(false)
  let (isFollowingAll, setIsFollowingAll) = Bindings.ReactState.useBoolState(false)
  let seenRecommendationRef = React.useRef(None)
  let visibilityRef = React.useRef(Nullable.null)
  let recommendationKey =
    recId->Nullable.fromOption->Nullable.toOption->Option.getOr("legacy") ++ ":" ++ Pack.uri(view)
  let onVisible = React.useCallback5(() => {
    if (
      Bindings.JsValue.isTruthy(recId) &&
      !(
        seenRecommendationRef.current->Option.mapOr(
          false,
          previous => previous == recommendationKey,
        )
      )
    ) {
      seenRecommendationRef.current = Some(recommendationKey)
      ax->PostUi.metric(
        "starterPack:suggestion:seen",
        dict{
          "logContext": Bindings.JsValue.toUnknown("Onboarding"),
          "starterPack": Bindings.JsValue.toUnknown(Pack.uri(view)),
          "recId": Bindings.JsValue.toUnknown(recId),
          "position": Bindings.JsValue.toUnknown(position),
        },
      )
    }
  }, (ax, position, recId, recommendationKey, Pack.uri(view)))
  let onLayout = Layout.useOnboardingScrollViewVisibility(visibilityRef, onVisible)

  let onFollowAll = () =>
    StarterPackHeaderUi.followStarterPackMembers(
      () => {
        if Bindings.JsValue.isTruthy(Pack.list(view)) {
          setIsProcessing(true)
          true
        } else {
          false
        }
      },
      () =>
        ListMembersQueries.getAllListMembers(
          appviewClient,
          StarterPackQueries.requiredList(view)->RescriptAtproto.Graph.listUri,
        ),
      members =>
        members
        ->Array.filter(item => {
          let profile = Profile.listItemSubjectProfile(item)
          Profile.did(profile) != "did:plc:pifkcjimdcfwaxkanzhwxufp" &&
          !(
            currentAccount
            ->Nullable.toOption
            ->Option.mapOr(false, account => Profile.did(profile) == account.did)
          ) &&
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
        OnboardingFollow.bulkWriteFollows(
          pdsClient,
          appviewClient,
          dids,
          Some({uri: Pack.uri(view), cid: Pack.cid(view)}),
        ),
      error => {
        setIsProcessing(false)
        AccountDataDialogsUi.showError(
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
        AccountDataDialogsUi.showError(
          l(Lingui.msgTag`An error occurred while trying to follow all`),
          {kind: #error},
        )
        StarterPackScreenUi.logError("Failed to follow all accounts", {safeMessage: error})
      },
      (dids, followUris) => {
        setIsFollowingAll(true)
        setIsProcessing(false)
        StarterPackHeaderUi.batchedUpdates(() => {
          for did of dids {
            FindContactsSettingsUi.updateProfileShadow(
              queryClient,
              did,
              {followingUri: followUris->Map.get(did)},
            )
          }
        })
        AccountSecurityUi.showSuccess(
          l(Lingui.msgTag`All accounts have been followed!`),
          {kind: #success},
        )
        ax->PostUi.metric(
          "starterPack:followAll",
          dict{
            "logContext": Bindings.JsValue.toUnknown("Onboarding"),
            "starterPack": Bindings.JsValue.toUnknown(Pack.uri(view)),
            "count": Bindings.JsValue.toUnknown(Array.length(dids)),
            "recId": Bindings.JsValue.toUnknown(recId),
            "position": Bindings.JsValue.toUnknown(position),
          },
        )
      },
    )
  switch LexiconBindings.asType(LexiconBindings.starterPack, record) {
  | Nullable.Value(record) =>
    let profileCount = gtPhone ? 11 : 8
    let profiles =
      Pack.listItemsSample(view)
      ->Nullable.toOption
      ->Option.mapOr([], items =>
        items->Array.slice(~start=0, ~end=profileCount)->Array.map(item => item.subject)
      )
    <Bindings.NativeView.VisibilityLayout
      ref=visibilityRef
      onLayout
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.pLg,
        RescriptUi.gapMd,
        RescriptUi.border,
        RescriptUi.roundedLg,
        RescriptUi.overflowHidden,
        Style.Object(t.atoms.border_contrast_medium),
      ])}
    >
      <SearchStarterPackCard.Avatars
        profiles
        numPending={Int.toFloat(profileCount)}
        total={Pack.list(view)
        ->Nullable.toOption
        ->Option.mapOr(Nullable.undefined, list => list.listItemCount)}
      />
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.flexRow,
          RescriptUi.alignEnd,
          RescriptUi.gapLg,
          RescriptUi.web(
            Style.Object(
              dict{
                "position": Bindings.JsValue.toUnknown("static"),
                "zIndex": Bindings.JsValue.toUnknown("unset"),
              },
            ),
          ),
        ])}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
          <RescriptUi.Text
            emoji=true
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
            ])}
            numberOfLines=1.
          >
            {React.string(record.name)}
          </RescriptUi.Text>
          <RescriptUi.Text
            emoji=true
            style={Style.Array([
              RescriptUi.textXs,
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.leadingSnug,
            ])}
            numberOfLines=2.
          >
            {switch record.description {
            | Nullable.Value(text) => React.string(text)
            | Nullable.Null => React.null
            | Nullable.Undefined => Bindings.ReactElements.undefined
            }}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <FindContactsSettingsUi.Button
          label={l(Lingui.msgTag`Follow all`)}
          disabled={isProcessing || isFollowingAll}
          onPress=onFollowAll
          color=#secondary
          size=#small
          style={Style.Array([RescriptUi.z50])}
        >
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Follow all"}))}
          </BadgeUi.ButtonText>
          {isFollowingAll
            ? <BadgeUi.SizedButtonIcon icon={SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"} />
            : isProcessing
            ? <BadgeUi.SizedButtonIcon icon=loaderIcon />
            : Bindings.ReactElements.falseNode}
        </FindContactsSettingsUi.Button>
      </Bindings.NativeView>
    </Bindings.NativeView.VisibilityLayout>
  | _ => React.null
  }
})

let make = \"StarterPackCard"
