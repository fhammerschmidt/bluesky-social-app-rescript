module Types = GroupedNotificationTypes
module Profile = ProfileModeration

type notificationGroup = {...Types.actorGroup, count: float}
type groupActorsPage = {dids: array<string>, profiles: array<Types.profile>}
@module("#/env") external isNative: bool = "IS_NATIVE"

@module("./moderate")
external isActorHidden: (Types.profile, option<Profile.options>) => bool = "isActorHidden"

// Babel's native output shortcuts arrays; the web destructuring consumes the
// original iterator. Neither path copies profile views.
let splitItems = items => {
  let items = Types.asArray(items)
  if isNative {
    let all = JsArray.babelToArray(items)
    let first = JsArray.getAtNumber(all, 0.0)
    (first, JsArray.sliceFrom(JsArray.babelArrayLikeToArray(all), 1.0))
  } else {
    let first = ref(Nullable.undefined)
    let firstSeen = ref(false)
    let rest = []
    for item of Array.asIterable(items) {
      if firstSeen.contents {
        rest->Array.push(item)->ignore
      } else {
        first.contents = Nullable.make(item)
        firstSeen.contents = true
      }
    }
    (Nullable.getUnsafe(first.contents), rest)
  }
}

let getNotificationGroup = notification =>
  switch notification {
  | Types.GroupSubscribedPost({items}) =>
    let (first, rest) = splitItems(items)
    let actors = Types.singleton(first.actor)
    let rawActors = Types.asArray(actors)
    for item of Array.asIterable(rest) {
      let actor = item.actor
      if !JsArray.some(rawActors, other => Profile.did(other) === Profile.did(actor)) {
        rawActors->Array.push(actor)->ignore
      }
    }
    {actors, actorDids: JsArray.map(rawActors, Profile.did), count: JsArray.rawLength(rawActors)}
  | GroupLike({actors, actorDids, count})
  | GroupRepost({actors, actorDids, count})
  | GroupLikeViaRepost({actors, actorDids, count})
  | GroupRepostViaRepost({actors, actorDids, count})
  | GroupGeneratorLike({actors, actorDids, count})
  | GroupFollow({actors, actorDids, count}) => {actors, actorDids, count}
  }

let \"GROUP_ACTORS_PAGE_SIZE" = 25.0

let getUnresolvedActorDids = (group: Types.actorGroup) => {
  let resolved = Set.fromArray(JsArray.map(Types.asArray(group.actors), Profile.did))
  JsArray.filter(group.actorDids, did => !(resolved->Set.has(did)))
}

let getNextActorDids = (unresolvedDids, pages) => {
  let requested = Set.fromArray(JsArray.flatMap(pages, page => page.dids))
  JsArray.filter(unresolvedDids, did => !(requested->Set.has(did)))->JsArray.slice(
    0.0,
    \"GROUP_ACTORS_PAGE_SIZE",
  )
}

let createGroupActorsPage = (dids, profiles) => {
  let byDid = Map.fromArray(JsArray.map(profiles, profile => (Profile.did(profile), profile)))
  {
    dids,
    profiles: JsArray.flatMap(dids, did => {
      let profile = JsMap.getRaw(byDid, did)
      JsValue.isTruthy(profile) ? [Nullable.getUnsafe(profile)] : []
    }),
  }
}

let selectLoadedActors = (pages, unresolvedDids, moderationOpts) => {
  let unresolved = Set.fromArray(unresolvedDids)
  let seen = Set.make()
  JsArray.flatMap(pages, page => page.profiles)->JsArray.filter(profile => {
    if !(unresolved->Set.has(Profile.did(profile))) || seen->Set.has(Profile.did(profile)) {
      false
    } else {
      seen->Set.add(Profile.did(profile))->ignore
      !isActorHidden(profile, moderationOpts)
    }
  })
}
