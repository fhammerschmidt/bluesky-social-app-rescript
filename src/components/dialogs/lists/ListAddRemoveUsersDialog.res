module Graph = RescriptAtproto.Graph
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module Picker = SearchablePeopleListState
module P = DmProfilePickerUi

type change = [#add | #remove]
type changeCallback = (change, Profile.view) => unit
type props = {control: BadgeUi.dialogControl, list: Graph.listView, onChange?: changeCallback}
type membersResult = {data: Nullable.t<array<Graph.listItemView>>}

@module("#/state/queries/list-members")
external useMembers: string => membersResult = "useAllListMembersQuery"

type mutationOptions<'a> = {onSuccess: 'a => unit, onError: unknown => unit}
type addArgs = {listUri: string, actorDid: string}
type removeArgs = {listUri: string, actorDid: string, membershipUri: string}
type mutationResult<'a> = {mutate: 'a => unit, isPending: bool}

@module("#/state/queries/list-memberships")
external useAdd: mutationOptions<unknown> => mutationResult<addArgs> =
  "useListMembershipAddMutation"

@module("#/state/queries/list-memberships")
external useRemove: mutationOptions<unit> => mutationResult<removeArgs> =
  "useListMembershipRemoveMutation"

@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"
@module("#/components/Toast") external toast: string => unit = "show"
type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external toastWithOptions: (string, toastOptions) => unit = "show"

module DialogHandle = {
  type props = {difference?: bool, fill?: string}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module Outer = {
  type options = {fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    testID: string,
    nativeOptions: options,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Avatar = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}
  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    disabled: bool,
    size: [#small],
    variant: [#solid],
    color: [#secondary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module LoaderIcon = {
  type props = {icon: React.component<dict<unknown>>}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/components/Loader") external loader: React.component<dict<unknown>> = "Loader"
@unboxed type membership = | @as(false) NotMember | Member(string)

let getMembership = (listMembers, actorDid) =>
  switch listMembers {
  | Nullable.Value(listMembers) =>
    Some(
      switch listMembers->Array.find(item =>
        item->Graph.listItemSubject->Graph.subjectDid == actorDid
      ) {
      | Some(member) => Member(member->Graph.listItemUri)
      | None => NotMember
      },
    )
  | _ => None
  }

module UserResult = {
  @react.component
  let make = (
    ~profile,
    ~list,
    ~listMembers,
    ~onChange: option<changeCallback>,
    ~moderationOpts: Nullable.t<Profile.options>,
  ) => {
    let l = Lingui.useLingui().translate
    let membership = React.useMemo2(
      () => getMembership(listMembers, profile->Profile.did),
      (listMembers, profile->Profile.did),
    )
    let {mutate: listMembershipAdd, isPending: isAddingPending} = useAdd({
      onSuccess: _ => {
        toast(l(Lingui.msg({message: "Added to list"})))
        onChange->Option.forEach(f => f(#add, profile))
      },
      onError: e => toastWithOptions(cleanError(e), {kind: #error}),
    })
    let {mutate: listMembershipRemove, isPending: isRemovingPending} = useRemove({
      onSuccess: () => {
        toast(l(Lingui.msg({message: "Removed from list"})))
        onChange->Option.forEach(f => f(#remove, profile))
      },
      onError: e => toastWithOptions(cleanError(e), {kind: #error}),
    })
    let isMutating = isAddingPending || isRemovingPending
    let onToggleMembership = React.useCallback5(() =>
      switch membership {
      | None => ()
      | Some(NotMember) =>
        listMembershipAdd({listUri: list->Graph.listUri, actorDid: profile->Profile.did})
      | Some(Member(membershipUri)) =>
        listMembershipRemove({
          listUri: list->Graph.listUri,
          actorDid: profile->Profile.did,
          membershipUri,
        })
      }
    , (list, profile, membership, listMembershipAdd, listMembershipRemove))
    switch moderationOpts {
    | Nullable.Value(moderationOpts) =>
      <View style={Style.Array([Ui.flex1, Ui.pySm, DmRequestListUi.pxLg])}>
        <P.Header>
          <Avatar profile moderationOpts />
          <View style={Style.Array([Ui.flex1])}>
            <P.Name profile moderationOpts />
            <P.Handle profile />
          </View>
          {switch membership {
          | None => React.null
          | Some(membership) =>
            <Button
              label={membership == NotMember
                ? l(Lingui.msg({message: "Add user to list"}))
                : l(Lingui.msg({message: "Remove user from list"}))}
              onPress=onToggleMembership
              disabled=isMutating
              size=#small
              variant=#solid
              color=#secondary
            >
              {isMutating
                ? <LoaderIcon icon=loader />
                : <DmRequestListUi.ButtonText>
                    {membership == NotMember
                      ? Lingui.trans(Lingui.msg({message: "Add"}))
                      : Lingui.trans(Lingui.msg({message: "Remove"}))}
                  </DmRequestListUi.ButtonText>}
            </Button>
          }}
        </P.Header>
      </View>
    | _ => React.null
    }
  }
}

module DialogInner = {
  @react.component
  let make = (~list, ~onChange: option<changeCallback>) => {
    let l = Lingui.useLingui().translate
    let moderationOpts = DmInfoPanelUi.useModerationOpts()
    let {data: listMembers} = useMembers(list->Graph.listUri)
    let renderProfileCard = React.useCallback4(item =>
      switch item {
      | Picker.Profile({profile}) => <UserResult profile onChange listMembers list moderationOpts />
      | _ => React.null
      }
    , (onChange, listMembers, list, moderationOpts))
    React.jsx(
      SearchablePeopleList.\"SearchablePeopleList",
      {title: l(Lingui.msg({message: "Add people to list"})), renderProfileCard},
    )
  }
}

let \"ListAddRemoveUsersDialog" = ({control, list, ?onChange}: props) =>
  <Outer control testID="listAddRemoveUsersDialog" nativeOptions={{fullHeight: true}}>
    <DialogHandle />
    <DialogInner list onChange />
  </Outer>

let \"ListAddRemoveUsersDialog" = React.component(\"ListAddRemoveUsersDialog")

let make = \"ListAddRemoveUsersDialog"
