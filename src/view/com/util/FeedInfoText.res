module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type props = {uri: string, href: string, numberOfLines?: float, style: Style.t}

let \"FeedNameText" = React.component((props: props) => {
  let {uri, href, ?numberOfLines, style} = props
  let {data, isError} = FeedSourceInfo.useFeedSourceInfoQuery({uri: uri})
  let fallback = () => uri->String.split("/")->Array.pop->Option.getOr("")
  let displayName = switch data {
  | Nullable.Value(feed) =>
    let name = FeedSourceInfo.displayName(feed)
    Some(JsValue.isTruthy(name) ? name : fallback())
  | _ if isError => Some(fallback())
  | _ => None
  }
  switch displayName {
  | Some(name) =>
    <Ui.WebOnlyInlineLinkText to=href label=name style numberOfLines=?numberOfLines emoji=true>
      {React.string(DisplayNames.sanitizeDisplayName(name, Nullable.undefined))}
    </Ui.WebOnlyInlineLinkText>
  | None =>
    <LoadingPlaceholder
      width={Number(80.0)}
      height={Number(8.0)}
      style={Style.Array([
        Ui.ml2xs,
        Ui.platform({
          native: Style.Array([Ui.mt2xs]),
          web: Style.Array([Style.Object(dict{"top": JsValue.toUnknown(-1.0)})]),
        }),
      ])}
    />
  }
})

let make = \"FeedNameText"
