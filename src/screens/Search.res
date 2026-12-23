module ShellView = {
  let make = Shell.\"SearchScreenShell"
}

type params = {q: Nullable.t<string>}
type route = {params: Nullable.t<params>}
type props = {route: Nullable.t<route>}

let queryParam = (props: props) => {
  let? Some(route) = props.route->Nullable.toOption
  let? Some(params) = route.params->Nullable.toOption
  params.q->Nullable.toOption
}

let \"SearchScreen" = React.component((props: props) =>
  <ShellView
    queryParam={props->queryParam->Option.getOr("")} testID="searchScreen" isExplore=true
  />
)
