module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph
module Profile = Bindings.ProfileModeration

module Empty = {
  @react.component
  let make = () => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.gap2xl,
        RescriptUi.platform({
          web: Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(100)}),
          native: Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(64)}),
        }),
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXs, RescriptUi.alignCenter])}>
        {React.jsx(
          SvgIconBulletList.\"BulletList_Stroke2_Corner0_Rounded",
          dict{
            "size": Bindings.JsValue.toUnknown("xl"),
            "style": Bindings.JsValue.toUnknown(
              Style.Object(
                dict{
                  "color": Bindings.JsValue.toUnknown(
                    t.atoms.border_contrast_medium->MessageItemUi.borderColor,
                  ),
                },
              ),
            ),
          },
        )}
        <RescriptUi.Text style={Style.Array([RescriptUi.textCenter])}>
          {Lingui.trans(Lingui.msgTag`You have no lists.`)}
        </RescriptUi.Text>
      </Bindings.NativeView>
    </Bindings.NativeView>
  }
}

module ListItem = {
  @react.component
  let make = (
    ~listWithMembership: UserAddRemoveListsUi.item,
    ~profile,
    ~onAdd: option<string => unit>,
    ~onRemove: option<string => unit>,
  ) => {
    let l = Lingui.useLingui().translate
    let t = RescriptUi.useTheme()
    let queryClient = Bindings.ReactQuery.useQueryClient()
    let {currentAccount} = StarterPackCardUi.useSession()
    let {list, listItem} = listWithMembership
    let isMember = Bindings.JsValue.isTruthy(listItem)
    let {
      mutate: addMembership,
      isPending: isPendingAdd,
    } = ListMembershipsQueries.useListMembershipAddMutation(
      Some({
        subject: profile,
        onSuccess: data => {
          ListAddRemoveUsersDialog.toast(l(Lingui.msgTag`Added to list`))
          onAdd->Option.forEach(f => f(list->Graph.listUri))
          ListsWithMembershipQueries.updateListMembershipOptimistically({
            queryClient,
            actor: profile->Profile.did,
            listUri: list->Graph.listUri,
            membershipUri: RescriptAtproto.AtUri.uriStringToString(data.uri),
            subject: {
              did: profile->Profile.did,
              handle: profile->Profile.handle,
              displayName: PostUi.displayName(profile),
            },
          })
        },
        onError: err => {
          let err = Bindings.JsValue.toUnknown(err)
          if !GroupChatJoinUi.isNetworkError(err) {
            StepSuggestedAccounts.logError("Failed to add to list", {safeMessage: err})
          }
          ListAddRemoveUsersDialog.toastWithOptions(
            l(Lingui.msgTag`Failed to add to list`),
            {kind: #error},
          )
        },
      }),
    )
    let {
      mutate: removeMembership,
      isPending: isPendingRemove,
    } = ListMembershipsQueries.useListMembershipRemoveMutation(
      Some({
        onSuccess: _ => {
          ListAddRemoveUsersDialog.toast(l(Lingui.msgTag`Removed from list`))
          onRemove->Option.forEach(f => f(list->Graph.listUri))
          ListsWithMembershipQueries.removeListMembershipOptimistically({
            queryClient,
            actor: profile->Profile.did,
            listUri: list->Graph.listUri,
          })
        },
        onError: err => {
          let err = Bindings.JsValue.toUnknown(err)
          if !GroupChatJoinUi.isNetworkError(err) {
            StepSuggestedAccounts.logError("Failed to remove from list", {safeMessage: err})
          }
          ListAddRemoveUsersDialog.toastWithOptions(
            l(Lingui.msgTag`Failed to remove from list`),
            {kind: #error},
          )
        },
      }),
    )
    let isPending = isPendingAdd || isPendingRemove
    let handleToggleMembership = () => {
      if !isPending {
        if !isMember {
          addMembership({listUri: list->Graph.listUri, actorDid: profile->Profile.did})
        } else {
          switch listItem {
          | Nullable.Value(listItem) if listItem->Graph.listItemUri->Bindings.JsValue.isTruthy =>
            removeMembership({
              listUri: list->Graph.listUri,
              actorDid: profile->Profile.did,
              membershipUri: listItem->Graph.listItemUri,
            })
          | _ => UserAddRemoveListsUi.logError("Cannot remove: missing membership URI")
          }
        }
      }
    }
    let creator = list->Graph.listCreator
    let isCreator = switch currentAccount {
    | Nullable.Value(account) => creator->Graph.creatorDid == account.did
    | _ => false
    }
    <Bindings.NativeView
      testID={"toggleBtn-" ++ Graph.listName(list)}
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.pyMd,
        RescriptUi.gapMd,
      ])}
    >
      <UserAddRemoveListsUi.Avatar size=40.0 avatar={list->Graph.listAvatar} kind=#list />
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
          numberOfLines=1.0
        >
          {React.string(DisplayNames.sanitizeDisplayName(list->Graph.listName, Nullable.undefined))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
          numberOfLines=1.0
        >
          {list->Graph.listPurpose == "app.bsky.graph.defs#curatelist"
            ? (
                isCreator
                  ? Lingui.trans(Lingui.msgTag`User list by you`)
                  : Lingui.trans(
                      Lingui.msgTag`User list by ${Lingui.Text(
                        Handles.sanitizeHandle(creator->Graph.creatorHandle, Some("@"), None),
                      )}`,
                    )
              )
            : Bindings.ReactElements.falseNode}
          {list->Graph.listPurpose == "app.bsky.graph.defs#modlist"
            ? (
                isCreator
                  ? Lingui.trans(Lingui.msgTag`Moderation list by you`)
                  : Lingui.trans(
                      Lingui.msgTag`Moderation list by ${Lingui.Text(
                        Handles.sanitizeHandle(creator->Graph.creatorHandle, Some("@"), None),
                      )}`,
                    )
              )
            : Bindings.ReactElements.falseNode}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <UserAddRemoveListsUi.MembershipButton
        testID={"user-" ++ Profile.handle(profile) ++ "-addBtn"}
        label={isMember ? l(Lingui.msgTag`Remove`) : l(Lingui.msgTag`Add`)}
        onPress=handleToggleMembership
        disabled=isPending
        size=#tiny
        color={isMember ? #secondary : #primary_subtle}
      >
        {isPending
          ? <ListAddRemoveUsersDialog.LoaderIcon icon=ListAddRemoveUsersDialog.loader />
          : Bindings.ReactElements.falseNode}
        <BadgeUi.ButtonText>
          {isMember ? Lingui.trans(Lingui.msgTag`Remove`) : Lingui.trans(Lingui.msgTag`Add`)}
        </BadgeUi.ButtonText>
      </UserAddRemoveListsUi.MembershipButton>
    </Bindings.NativeView>
  }
}

type loadingItem = {}

module ListsContent = {
  @react.component
  let make = (
    ~profile: option<Profile.view>,
    ~onAdd: option<string => unit>,
    ~onRemove: option<string => unit>,
  ) => {
    let t = RescriptUi.useTheme()
    let control = AfterReportUi.useDialogContext()
    let l = Lingui.useLingui().translate
    let {gtMobile} = RescriptUi.useBreakpoints()
    let {
      data,
      isError,
      isLoading,
      hasNextPage,
      isFetchingNextPage,
      fetchNextPage,
    } = ListsWithMembershipQueries.useListsWithMembershipQuery({
      actor: profile->Option.map(Profile.did)->Nullable.fromOption,
    })
    let listItems = switch data {
    | Nullable.Value(data) => data.pages->Array.flatMap(page => page.listsWithMembership)
    | _ => []
    }
    let onEndReached = async () => {
      if !isFetchingNextPage && hasNextPage && !isError {
        try {
          let _ = await fetchNextPage()
        } catch {
        | _ => ()
        }
      }
    }
    let renderItem = ({UserAddRemoveListsUi.FlatList.item: item}) =>
      switch profile {
      | Some(profile) => <ListItem listWithMembership=item profile onAdd onRemove />
      | None => React.null
      }
    let onClose = () => control->BadgeUi.close
    let listHeader =
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.justifyBetween,
          RescriptUi.alignCenter,
          RescriptUi.flexRow,
          RescriptUi.pbLg,
          Style.Object(t.atoms.bg),
          gtMobile ? RescriptUi.pt2xl : RescriptUi.ptXl,
        ])}
      >
        <RescriptUi.Text style={Style.Array([RescriptUi.textLg, RescriptUi.fontSemiBold])}>
          {switch profile {
          | Some(profile) =>
            Lingui.trans(
              Lingui.msgTag`Update ${Lingui.Text(
                CreateSanitizedDisplayName.createSanitizedDisplayName(
                  profile,
                  Some(true),
                  Nullable.undefined,
                ),
              )} in Lists`,
            )
          | None => Lingui.trans(Lingui.msgTag`Update in Lists`)
          }}
        </RescriptUi.Text>
        <UserAddRemoveListsUi.CloseButton
          testID="doneBtn"
          label={l(Lingui.msgTag`Close`)}
          onPress=onClose
          variant=#ghost
          color=#secondary
          size=#small
          shape=#round
          style={Style.Object(dict{"margin": Bindings.JsValue.toUnknown(-8)})}
        >
          <LanguagePickerUi.ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
        </UserAddRemoveListsUi.CloseButton>
      </Bindings.NativeView>
    let renderList = (items, renderItem, keyExtractor) =>
      <UserAddRemoveListsUi.FlatList
        data=items
        renderItem
        keyExtractor
        onEndReached={() => onEndReached()->ignore}
        onEndReachedThreshold=0.1
        stickyHeaderIndices={DraftUi.webIndices([0])}
        listHeader
        listFooter={isFetchingNextPage
          ? Some(
              <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.pyLg])}>
                <UserAddRemoveListsUi.Loader size=#lg />
              </Bindings.NativeView>,
            )
          : None}
        listEmpty={!isLoading && Bindings.JsValue.isTruthy(data) ? Some(<Empty />) : None}
        webInnerContentContainerStyle={Style.Array([DraftUi.py0])}
        style={RescriptUi.platform({
          web: Style.Array([RescriptUi.px2xl, RescriptUi.pbMd]),
          native: Style.Array([RescriptUi.px2xl, RescriptUi.ptLg]),
        })}
      />
    if isLoading {
      renderList(
        [({}: loadingItem)],
        _ =>
          <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter, DraftUi.py2xl])}>
            <UserAddRemoveListsUi.Loader size=#xl />
          </Bindings.NativeView>,
        _ => "lists_dialog_loader",
      )
    } else {
      renderList(listItems, renderItem, item => item.ListsWithMembershipQueries.list->Graph.listUri)
    }
  }
}

@react.component
let make = (~control, ~profile: option<Profile.view>, ~onAdd=?, ~onRemove=?) =>
  <ListAddRemoveUsersDialog.Outer
    control testID="userAddRemoveListsDialog" nativeOptions={{fullHeight: true}}
  >
    <ListAddRemoveUsersDialog.DialogHandle />
    <ListsContent profile onAdd onRemove />
  </ListAddRemoveUsersDialog.Outer>

let \"UserAddRemoveListsDialog" = make
