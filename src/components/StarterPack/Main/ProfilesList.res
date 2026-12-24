module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Graph = RescriptAtproto.Graph
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Admonition = StarterPackMainUi.Admonition

module OptedOutControls = {
  @react.component
  let make = (~item, ~listUri, ~canRemove) => {
    let l = Lingui.useLingui().translate
    let ax = PostUi.useAnalytics()
    let (isRemoved, setIsRemoved) = Bindings.ReactState.useBoolState(false)
    let {
      mutate: removeMembership,
      isPending,
    } = ListMembershipsQueries.useListMembershipRemoveMutation(
      Some({
        onSuccess: _ => {
          setIsRemoved(true)
          ListAddRemoveUsersDialog.toast(l(Lingui.msgTag`Removed from Starter Pack`))
        },
        onError: error =>
          ListAddRemoveUsersDialog.toastWithOptions(
            ListAddRemoveUsersDialog.cleanError(Bindings.JsValue.toUnknown(error)),
            {kind: #error},
          ),
      }),
    )
    if isRemoved {
      React.null
    } else {
      <Admonition.Outer kind=#info style={Style.Array([Ui.mtSm])}>
        <Admonition.Row style={Style.Array([Ui.alignCenter])}>
          <Admonition.Icon />
          <Admonition.Content>
            <Admonition.Text>
              {Lingui.trans(Lingui.msgTag`Opted out of this Starter Pack`)}
            </Admonition.Text>
          </Admonition.Content>
          {canRemove
            ? <Admonition.Button
                label={l(Lingui.msgTag`Remove user from Starter Pack`)}
                color=#secondary
                disabled=isPending
                onPress={() => {
                  ax->PostUi.metric(
                    "starterPack:removeUser",
                    dict{"context": Bindings.JsValue.toUnknown("opt-out")},
                  )
                  removeMembership({
                    listUri,
                    actorDid: item->Graph.listItemSubject->Graph.subjectDid,
                    membershipUri: Graph.listItemUri(item),
                  })
                }}
              >
                {isPending
                  ? <StarterPackWizardUi.LoaderIcon icon=StarterPackWizardUi.loaderIcon />
                  : <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Remove`)}</BadgeUi.ButtonText>}
              </Admonition.Button>
            : React.null}
        </Admonition.Row>
      </Admonition.Outer>
    }
  }
}

type props = {
  ref?: Bindings.ReactRef.t<ProfileSectionUi.sectionRef>,
  listUri: string,
  moderationOpts: Profile.options,
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
}

let keyExtractor = Graph.listItemUri

let \"ProfilesListImpl" = ({listUri, moderationOpts, headerHeight, scrollElRef}: props, ref) => {
  let t = Ui.useTheme()
  let bottomBarOffset = ProfileStarterPacksUi.useBottomBarOffset(headerHeight)
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let {currentAccount} = ListQueryContext.useSession()
  let accountDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let {data, refetch, isError} = ListMembersQueries.useAllListMembersQuery(Nullable.make(listUri))
  let (isPTRing, setIsPTRing) = Bindings.ReactState.useBoolState(false)
  // Server's newest-first order is inverted on a new filtered array.
  let listItems =
    data
    ->Nullable.toOption
    ->Option.map(items => {
      let items = items->Array.filter(item => {
        let profile = Profile.listItemSubjectProfile(item)
        !BlockedAndMuted.isBlockedOrBlocking(profile) &&
        !(
          Profile.associated(profile)->Option.mapOr(
            false,
            a => Bindings.JsValue.isTruthy(a.labeler),
          )
        )
      })
      items->Array.reverse
      items
    })
  let isOwn = Some(RescriptAtproto.AtUri.make(listUri)->RescriptAtproto.AtUri.host) === accountDid
  let getSortedProfiles = items => {
    let sorted = items->Array.copy
    sorted->Array.sort((a, b) => {
      let aOpted = Graph.subjectOptedOut(a)
      let bOpted = Graph.subjectOptedOut(b)
      if aOpted !== bOpted {
        Bindings.JsValue.isTruthy(aOpted) ? -1. : 1.
      } else if isOwn {
        if Some(a->Graph.listItemSubject->Graph.subjectDid) === accountDid {
          -1.
        } else if Some(b->Graph.listItemSubject->Graph.subjectDid) === accountDid {
          1.
        } else {
          0.
        }
      } else {
        0.
      }
    })
    sorted
  }
  StarterPackMainUi.useScrollToTop(ref, scrollElRef, headerHeight)
  let renderItem = ({Bindings.NativeControls.FlatList.item: item, index}) =>
    <Bindings.NativeView
      style={Style.Array([
        Ui.pLg,
        Style.Object(t.atoms.border_contrast_low),
        ProfileFollowListUi.isWeb || index != 0 ? Ui.borderT : Style.False,
      ])}
    >
      <ProfileCardUi.Default
        profile={Profile.listItemSubjectProfile(item)}
        moderationOpts
        logContext=#StarterPackProfilesList
        position=None
        contextProfileDid=None
        onPress=None
      />
      {Bindings.JsValue.isTruthy(Graph.subjectOptedOut(item))
        ? <OptedOutControls item listUri canRemove=isOwn />
        : React.null}
    </Bindings.NativeView>
  let onRefresh = async () => {
    setIsPTRing(true)
    let _ = await refetch()
    setIsPTRing(false)
  }
  switch listItems {
  | None =>
    <Bindings.NativeView
      style={Style.Array([
        Lists.hFullVh,
        Style.Object(
          dict{
            "marginTop": Bindings.JsValue.toUnknown(headerHeight),
            "marginBottom": Bindings.JsValue.toUnknown(bottomBarOffset),
          },
        ),
      ])}
    >
      <Lists.Placeholder isLoading=true isError onRetry=refetch />
    </Bindings.NativeView>
  | Some(items) =>
    <StarterPackMainUi.List
      data={getSortedProfiles(items)}
      renderItem
      keyExtractor
      ref=scrollElRef
      headerOffset=headerHeight
      listFooterComponent={<Lists.Footer
        style={Style.Object(
          dict{
            "paddingBottom": Bindings.JsValue.toUnknown(bottomBarOffset),
            "borderTopWidth": Bindings.JsValue.toUnknown(0),
          },
        )}
      />}
      showsVerticalScrollIndicator=false
      desktopFixedHeight=true
      initialNumToRender
      refreshing=isPTRing
      onRefresh={() => onRefresh()->ignore}
    />
  }
}

let \"ProfilesList" = Bindings.ReactState.forwardRefWithRefs(\"ProfilesListImpl")
let make = \"ProfilesList"
