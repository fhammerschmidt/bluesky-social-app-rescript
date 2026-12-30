module Profile = ProfileModeration
module Lingui = Bindings.Lingui

module ShellView = {
  let make = Shell.\"SearchScreenShell"
}

type params = {name: string, q: option<string>}
type route = {params: params}
type props = {route: route}

let \"ProfileSearchScreen" = React.component((props: props) => {
  let {name, q} = props.route.params
  let queryParam = q->Option.getOr("")
  let {translate: l} = Lingui.useLingui()
  let {currentAccount} = SearchShellUi.useSession()
  let {data: resolvedDid} = ProfileScreenUi.useResolveDidQuery(name)
  let profile = ProfileQueries.useProfileQuery({did: resolvedDid})->ReactQuery.fullDataObserved
  let handle = profile->Nullable.toOption->Option.map(Profile.handle)
  let fixedParams = React.useMemo2(() => dict{"author": handle->Option.getOr(name)}, (handle, name))
  let inputPlaceholder = switch profile {
  | Nullable.Value(profile) =>
    if (
      currentAccount->Nullable.toOption->Option.map(account => account.did) ===
        Some(Profile.did(profile))
    ) {
      l(Lingui.msg({message: "Search my posts"}))
    } else {
      l(Lingui.msgTag`Search @${Lingui.Text(Profile.handle(profile))}'s posts`)
    }
  | _ => l(Lingui.msg({message: "Search..."}))
  }
  <ShellView navButton=#back inputPlaceholder fixedParams queryParam testID="searchPostsScreen" />
})
