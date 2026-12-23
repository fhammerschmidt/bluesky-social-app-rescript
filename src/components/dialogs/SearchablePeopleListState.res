module S = InitiateChatFlowState
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

@tag("type")
type item =
  | @as("profile") Profile({key: string, profile: Profile.view})
  | @as("existingChat") ExistingChat({key: string, convo: Util.convoWithDetails})
  | @as("empty") Empty({key: string, message: string})
  | @as("placeholder") Placeholder({key: string})
  | @as("error") Error({key: string})

let itemKey = item =>
  switch item {
  | Profile({key}) | ExistingChat({key}) | Empty({key}) | Placeholder({key}) | Error({key}) => key
  }

@send external sortWithOneArgument: (array<item>, item => int) => array<item> = "sort"
@send @variadic external unshiftAll: (array<item>, array<item>) => int = "unshift"
@send @variadic external pushAll: (array<item>, array<item>) => int = "push"

let sortByDeclaration = items =>
  items
  ->sortWithOneArgument(item =>
    switch item {
    | Profile({profile}) if Util.canBeMessaged(profile) => -1
    | _ => 1
    }
  )
  ->ignore

let buildItems = (
  ~l,
  ~searchText,
  ~results,
  ~isError,
  ~currentDid,
  ~follows: Nullable.t<S.follows>,
  ~convos: Nullable.t<S.convos>,
  ~showRecentConvos,
  ~sortByMessageDeclaration,
  ~matchingGroups: array<Util.convoWithDetails>,
  ~isSearchPending,
) => {
  let items = []
  let placeholders = Array.fromInitializer(~length=10, i => Placeholder({key: Int.toString(i)}))
  if isError {
    items
    ->Array.push(
      Empty({
        key: "empty",
        message: l(Lingui.msg({message: "We're having network issues, try again"})),
      }),
    )
    ->ignore
  } else if searchText != "" {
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
          sortByDeclaration(items)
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
  } else if showRecentConvos {
    switch (convos, follows) {
    | (Nullable.Value(convos), Nullable.Value(follows)) =>
      let usedDids = Set.make()
      convos.pages->Array.forEach((page: S.convoPage) =>
        page.convos->Array.forEach(convoView =>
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
        )
      )
      let followsItems = []
      follows.pages->Array.forEach((page: S.followsPage) =>
        page.follows->Array.forEach(profile => {
          if !(usedDids->Set.has(profile->Profile.did)) {
            followsItems->Array.push(Profile({key: profile->Profile.did, profile}))->ignore
          }
        })
      )
      if sortByMessageDeclaration {
        sortByDeclaration(followsItems)
      }
      items->pushAll(followsItems)->ignore
    | _ => items->pushAll(placeholders)->ignore
    }
  } else {
    switch follows {
    | Nullable.Value(follows) =>
      follows.pages->Array.forEach((page: S.followsPage) =>
        page.follows->Array.forEach(profile =>
          items->Array.push(Profile({key: profile->Profile.did, profile}))->ignore
        )
      )
      if sortByMessageDeclaration {
        sortByDeclaration(items)
      }
    | _ => items->pushAll(placeholders)->ignore
    }
  }
  items
}
