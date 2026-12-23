module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

@tag("type")
type item =
  | @as("newGroupChat") NewGroupChat({key: string})
  | @as("label") Label({key: string, message: string})
  | @as("profile") Profile({key: string, profile: Profile.view})
  | @as("existingChat") ExistingChat({key: string, convo: Util.convoWithDetails})
  | @as("empty") Empty({key: string, message: string})
  | @as("placeholder") Placeholder({key: string})
  | @as("error") Error({key: string})

let itemKey = item =>
  switch item {
  | NewGroupChat({key})
  | Label({key})
  | Profile({key})
  | ExistingChat({key})
  | Empty({key})
  | Placeholder({key})
  | Error({key}) => key
  }

type chatState = NewChat | NewGroupChat | GroupName

type state = {
  chatState: chatState,
  screenTitle: string,
  groupChatDids: array<string>,
  groupChatProfiles: array<Profile.view>,
  groupName: string,
  searchText: string,
}

@tag("type")
type action =
  | @as("startNewGroupChat") StartNewGroupChat({screenTitle: string})
  | @as("setDids") SetDids({groupChatDids: array<string>, groupChatProfiles: array<Profile.view>})
  | @as("removeDids")
  RemoveDids({groupChatDids: array<string>, groupChatProfiles: array<Profile.view>})
  | @as("startNameGroup") StartNameGroup({screenTitle: string})
  | @as("nameGroup") NameGroup({groupName: string})
  | @as("goBackFromNewGroupChat") GoBackFromNewGroupChat({screenTitle: string})
  | @as("goBackFromGroupName") GoBackFromGroupName({screenTitle: string})
  | @as("setSearchText") SetSearchText({searchText: string})

let reducer = (state, action) =>
  switch action {
  | StartNewGroupChat({screenTitle}) => {
      ...state,
      chatState: NewGroupChat,
      screenTitle,
      groupChatDids: [],
      groupChatProfiles: [],
      groupName: "",
    }
  | SetDids({groupChatDids, groupChatProfiles}) => {
      ...state,
      groupChatDids,
      groupChatProfiles,
      searchText: "",
    }
  | RemoveDids({groupChatDids, groupChatProfiles}) => {...state, groupChatDids, groupChatProfiles}
  | StartNameGroup({screenTitle}) => {...state, chatState: GroupName, screenTitle, searchText: ""}
  | NameGroup({groupName}) => {...state, groupName}
  | GoBackFromNewGroupChat({screenTitle}) => {
      chatState: NewChat,
      screenTitle,
      groupChatDids: [],
      groupChatProfiles: [],
      groupName: "",
      searchText: "",
    }
  | GoBackFromGroupName({screenTitle}) => {
      ...state,
      chatState: NewGroupChat,
      screenTitle,
      groupName: "",
    }
  | SetSearchText({searchText}) => {...state, searchText}
  }

type followsPage = {follows: array<Profile.view>}
type follows = {pages: array<followsPage>}
type convoPage = {convos: array<DmLexicon.convo>}
type convos = {pages: array<convoPage>}
@send external unshift: (array<item>, item) => int = "unshift"
@send @variadic external unshiftAll: (array<item>, array<item>) => int = "unshift"
@send @variadic external pushAll: (array<item>, array<item>) => int = "push"

let buildItems = (
  ~state,
  ~isError,
  ~convos: Nullable.t<convos>,
  ~l,
  ~results,
  ~currentDid,
  ~follows: Nullable.t<follows>,
  ~groupChatDisabled,
  ~showRecentConvos,
  ~isConvosError,
  ~sortByMessageDeclaration,
  ~matchingGroups: array<Util.convoWithDetails>,
  ~isSearchPending,
) => {
  let items = []
  let checker = state.chatState == NewGroupChat ? Util.canBeAddedToGroup : Util.canBeMessaged
  let rank = item =>
    switch item {
    | Profile({profile}) if checker(profile) => 0
    | _ => 1
    }
  let placeholders = Array.fromInitializer(~length=10, i => Placeholder({key: Int.toString(i)}))
  if isError {
    items
    ->Array.push(
      Empty({
        key: "empty",
        message: l(Lingui.msg({message: "We’re having network issues, try again"})),
      }),
    )
    ->ignore
  } else if state.chatState == GroupName {
    state.groupChatProfiles->Array.forEach(profile =>
      items->Array.push(Profile({key: profile->Profile.did, profile}))->ignore
    )
    items
    ->unshift(Label({key: "members", message: l(Lingui.msg({message: "New group chat with:"}))}))
    ->ignore
  } else if state.searchText != "" {
    if isSearchPending {
      items->pushAll(placeholders)->ignore
    } else {
      switch results {
      | Nullable.Value(profiles) if profiles->Array.length > 0 =>
        profiles->Array.forEach(profile => {
          let did = profile->Profile.did
          if Some(did) !== currentDid {
            items->Array.push(Profile({key: did, profile}))->ignore
          }
        })
        if sortByMessageDeclaration {
          items->Array.sort((a, b) => Int.toFloat(rank(a) - rank(b)))
        }
      | _ => ()
      }
      items
      ->unshiftAll(
        matchingGroups->Array.map((convo: Util.convoWithDetails) => ExistingChat({
          key: convo.view.id,
          convo,
        })),
      )
      ->ignore
    }
  } else {
    let showsRecentConvos = state.chatState == NewChat && showRecentConvos
    switch (convos, follows) {
    | (Nullable.Value(convos), Nullable.Value(follows)) if showsRecentConvos =>
      let usedDids = Set.make()
      convos.pages->Array.forEach((page: convoPage) =>
        page.convos->Array.forEach(convoView => {
          switch Util.parseConvoView(convoView, currentDid) {
          | Null.Value(convo) =>
            switch (convo.kind, convo.primaryMember) {
            | (#group, _) => items->Array.push(ExistingChat({key: convo.view.id, convo}))->ignore
            | (#direct, Some(member))
              if PostUi.handle(member) != "missing.invalid" &&
                !(usedDids->Set.has(member->Profile.did)) =>
              usedDids->Set.add(member->Profile.did)
              items->Array.push(ExistingChat({key: convo.view.id, convo}))->ignore
            | _ => ()
            }
          | Null.Null => ()
          }
        })
      )
      follows.pages->Array.forEach((page: followsPage) =>
        page.follows->Array.forEach(profile => {
          if !(usedDids->Set.has(profile->Profile.did)) && checker(profile) {
            items->Array.push(Profile({key: profile->Profile.did, profile}))->ignore
          }
        })
      )
    | (_, Nullable.Value(follows)) if !showsRecentConvos || isConvosError =>
      follows.pages->Array.forEach((page: followsPage) =>
        page.follows->Array.forEach(profile => {
          if checker(profile) {
            items->Array.push(Profile({key: profile->Profile.did, profile}))->ignore
          }
        })
      )
    | _ => items->pushAll(placeholders)->ignore
    }
  }
  if (
    state.searchText == "" &&
    items->Array.length > 0 &&
    (state.chatState == NewChat || state.chatState == NewGroupChat)
  ) {
    items
    ->unshift(Label({key: "suggested", message: l(Lingui.msg({message: "Suggested"}))}))
    ->ignore
  }
  if state.chatState == NewChat && state.searchText == "" && !groupChatDisabled {
    items->unshift(NewGroupChat({key: "newGroupChat"}))->ignore
  }
  let profileDids = Set.make()
  items->Array.filter(item =>
    switch item {
    | Profile({profile}) =>
      let did = profile->Profile.did
      if profileDids->Set.has(did) {
        false
      } else {
        profileDids->Set.add(did)
        true
      }
    | _ => true
    }
  )
}

let removeDid = (state, did) => RemoveDids({
  groupChatDids: state.groupChatDids->Array.filter(d => d !== did),
  groupChatProfiles: state.groupChatProfiles->Array.filter(profile => profile->Profile.did !== did),
})

let setMembers = (state, items, dids) => {
  let added = dids->Array.filter(d => !(state.groupChatDids->Array.includes(d)))
  let removed = state.groupChatDids->Array.filter(d => !(dids->Array.includes(d)))
  let newDids = Array.concat(
    state.groupChatDids->Array.filter(d => !(removed->Array.includes(d))),
    added,
  )
  let kept =
    state.groupChatProfiles->Array.filter(profile => dids->Array.includes(profile->Profile.did))
  let keptDids = kept->Array.map(Profile.did)->Set.fromArray
  let addedProfiles = items->Array.filterMap(item =>
    switch item {
    | Profile({profile})
      if dids->Array.includes(profile->Profile.did) && !(keptDids->Set.has(profile->Profile.did)) =>
      Some(profile)
    | _ => None
    }
  )
  addedProfiles->Array.sort((a, b) =>
    Int.toFloat(dids->Array.indexOf(a->Profile.did) - dids->Array.indexOf(b->Profile.did))
  )
  SetDids({groupChatDids: newDids, groupChatProfiles: Array.concat(kept, addedProfiles)})
}
