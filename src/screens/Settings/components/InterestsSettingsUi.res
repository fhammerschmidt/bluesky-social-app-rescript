module Style = Bindings.NativeStyle
type interests = {tags: Nullable.t<array<string>>}
type preferences = {interests: interests}
type query = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"
type queryKey = array<unknown>
@module("#/state/queries/preferences") external preferencesKey: queryKey = "preferencesQueryKey"

@module("#/state/queries/useSuggestedStarterPacksQuery")
external starterPacksKey: unit => queryKey = "createSuggestedStarterPacksQueryKey"

@module("#/state/queries/trending/useGetSuggestedFeedsQuery")
external feedsKey: unit => queryKey = "createGetSuggestedFeedsQueryKey"

type empty = {}

@module("#/state/queries/trending/useGetSuggestedUsersForDiscoverQuery")
external discoverKey: empty => queryKey = "createGetSuggestedUsersForDiscoverQueryKey"

@module("#/state/queries/trending/useGetSuggestedUsersForExploreQuery")
external exploreKey: empty => queryKey = "createGetSuggestedUsersForExploreQueryKey"

@module("#/state/queries/trending/useGetSuggestedUsersForSeeMoreQuery")
external seeMoreKey: empty => queryKey = "createGetSuggestedUsersForSeeMoreQueryKey"

@module("#/alf") external useGutters: array<[#base]> => Style.t = "useGutters"
type itemContext = {hovered: bool, focused: bool, pressed: bool, selected: bool}
@module("#/components/forms/Toggle") external useItemContext: unit => itemContext = "useItemContext"

module Group = {
  type props = {
    values: array<string>,
    onChange: array<string> => promise<unit>,
    label: string,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module GroupItem = {
  type props = {name: Interests.interest, label: string, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Tip = {
  type props = {@as("type") kind: [#tip], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Loader = {
  type props = {size?: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Divider = {
  @module("#/components/Divider") external make: React.component<empty> = "Divider"
}

type toastError = {@as("type") kind: [#error]}
@module("#/components/Toast") external showError: (string, toastError) => unit = "show"
external fields: preferences => dict<unknown> = "%identity"
external interestFields: interests => dict<unknown> = "%identity"
external fromFields: dict<unknown> => preferences = "%identity"

let patch = (old, tags, updatedAt) =>
  switch old {
  | Nullable.Value(old) if Bindings.JsValue.isTruthy(old) =>
    Nullable.make(
      fromFields(
        dict{
          ...fields(old),
          "interests": Bindings.JsValue.toUnknown(
            dict{
              ...interestFields(old.interests),
              "tags": Bindings.JsValue.toUnknown(tags),
              "updatedAt": Bindings.JsValue.toUnknown(updatedAt),
            },
          ),
        },
      ),
    )
  | _ => old
  }
