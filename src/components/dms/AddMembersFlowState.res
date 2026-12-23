module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

type state = {
  groupChatDids: array<string>,
  groupChatProfiles: array<Profile.view>,
  searchText: string,
}

@tag("type")
type action =
  | @as("setDids") SetDids({groupChatDids: array<string>, groupChatProfiles: array<Profile.view>})
  | @as("removeDids")
  RemoveDids({groupChatDids: array<string>, groupChatProfiles: array<Profile.view>})
  | @as("setSearchText") SetSearchText({searchText: string})

@tag("type")
type item =
  | @as("label") Label({key: string, message: string})
  | @as("profile") Profile({key: string, profile: Profile.view})
  | @as("empty") Empty({key: string, message: string})
  | @as("placeholder") Placeholder({key: string})
  | @as("loading") Loading({key: string})

let itemKey = item =>
  switch item {
  | Label({key}) | Profile({key}) | Empty({key}) | Placeholder({key}) | Loading({key}) => key
  }

let reducer = (state, action) =>
  switch action {
  | SetDids({groupChatDids, groupChatProfiles}) => {
      groupChatDids,
      groupChatProfiles,
      searchText: "",
    }
  | RemoveDids({groupChatDids, groupChatProfiles}) => {...state, groupChatDids, groupChatProfiles}
  | SetSearchText({searchText}) => {...state, searchText}
  }

type followsPage = {follows: array<Profile.view>}
type follows = {pages: array<followsPage>}
@send external sortWithOneArgument: (array<item>, item => int) => array<item> = "sort"
@send external unshift: (array<item>, item) => int = "unshift"

let buildItems = (
  ~autocompleteResults,
  ~currentDid,
  ~follows,
  ~isAutocompleteFetching,
  ~isError,
  ~isMemberListPending,
  ~l,
  ~memberDidSet,
  ~searchText,
) => {
  if isMemberListPending {
    []
  } else {
    let items = []
    if isError {
      items
      ->Array.push(
        Empty({
          key: "empty",
          message: l(Lingui.msg({message: "We’re having network issues, try again"})),
        }),
      )
      ->ignore
    } else if searchText !== "" {
      switch autocompleteResults {
      | Nullable.Value(profiles) if profiles->Array.length > 0 =>
        profiles->Array.forEach(profile => {
          let did = profile->Profile.did
          if Some(did) !== currentDid && !(memberDidSet->Set.has(did)) {
            items->Array.push(Profile({key: did, profile}))->ignore
          }
        })
        // Preserve the original comparator, including its deliberate single
        // argument and native Array.sort ordering; this is a migration, not a
        // policy/order rewrite.
        items
        ->sortWithOneArgument(item =>
          switch item {
          | Profile({profile}) if Util.canBeAddedToGroup(profile) => -1
          | _ => 1
          }
        )
        ->ignore
      | _ => ()
      }
    } else {
      switch follows {
      | Nullable.Value(follows) =>
        follows.pages->Array.forEach(page =>
          page.follows->Array.forEach(profile => {
            if Util.canBeAddedToGroup(profile) {
              items->Array.push(Profile({key: profile->Profile.did, profile}))->ignore
            }
          })
        )
      | _ =>
        for i in 0 to 9 {
          items->Array.push(Placeholder({key: Int.toString(i)}))->ignore
        }
      }
    }
    if searchText == "" && items->Array.length > 0 {
      items
      ->unshift(Label({key: "suggested", message: l(Lingui.msg({message: "Suggested"}))}))
      ->ignore
    }
    if searchText !== "" && isAutocompleteFetching && items->Array.length > 0 {
      items->Array.push(Loading({key: "loading"}))->ignore
    } else if searchText !== "" && !isAutocompleteFetching && items->Array.length == 0 && !isError {
      items
      ->Array.push(Empty({key: "empty", message: l(Lingui.msg({message: "No results"}))}))
      ->ignore
    }
    items
  }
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
