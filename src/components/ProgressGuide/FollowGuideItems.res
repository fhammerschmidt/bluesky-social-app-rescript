@tag("type")
type item =
  | @as("profile") Profile({key: string, profile: ProfileModeration.view})
  | @as("empty") Empty({key: string, message: string})
  | @as("placeholder") Placeholder({key: string})
  | @as("error") Error({key: string})

let key = item =>
  switch item {
  | Profile({key}) | Empty({key}) | Placeholder({key}) | Error({key}) => key
  }

type phase = Fetching | NetworkIssue | Profiles(array<ProfileModeration.view>)

let build = (
  ~phase,
  ~resultsKey,
  ~currentDid,
  ~hasSearchText,
  ~isFetchingSearch,
  ~isSearchError,
  ~networkMessage,
  ~noResultsMessage,
) => {
  let items = switch phase {
  | Fetching =>
    JsArray.fromLengthWithIndex({length: 10.}, (_, index) => Placeholder({
      key: Int.toString(index),
    }))
  | NetworkIssue => [Empty({key: "empty", message: networkMessage()})]
  | Profiles(profiles) =>
    let seen = Set.make()
    let items = []
    for profile of Array.asIterable(profiles) {
      let did = ProfileModeration.did(profile)
      if seen->Set.has(did) || Some(did) === currentDid {
        continue
      }
      let following =
        ProfileModeration.viewer(profile)
        ->Nullable.toOption
        ->Option.flatMap(viewer => Nullable.toOption(viewer.following))
      if JsValue.isTruthy(following) {
        continue
      }
      seen->Set.add(did)
      items->Array.push(Profile({key: resultsKey ++ ":" ++ did, profile}))->ignore
    }
    items
  }
  if hasSearchText && !isFetchingSearch && items->Array.length === 0 && !isSearchError {
    items->Array.push(Empty({key: "empty", message: noResultsMessage()}))->ignore
  }
  items
}
