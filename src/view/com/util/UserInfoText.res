module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type props = {
  did: string,
  attr?: string,
  loading?: string,
  failed?: string,
  prefix?: string,
  style: Style.t,
}

type profile = {did: string, handle: string}
type query = {data: Nullable.t<profile>, isError: bool}
type queryOptions = {did: string, staleTime: float}

@module("#/state/queries/profile")
external useProfileQuery: queryOptions => query = "useProfileQuery"

@module("#/state/queries") @scope("STALE") external staleInfinity: float = "INFINITY"
@module("#/lib/routes/links") external makeProfileLink: profile => string = "makeProfileLink"
@get_index external attribute: (profile, string) => unknown = ""
@val external asString: unknown => string = "String"

let \"UserInfoText" = React.component((props: props) => {
  let attr = switch props.attr {
  | Some(attr) if JsValue.isTruthy(attr) => attr
  | _ => "handle"
  }
  let failed = switch props.failed {
  | Some(failed) if JsValue.isTruthy(failed) => failed
  | _ => "user"
  }
  let {data, isError} = useProfileQuery({did: props.did, staleTime: staleInfinity})
  let style = props.style
  if isError {
    <Ui.Text style numberOfLines=1.0>{React.string(failed)}</Ui.Text>
  } else {
    switch data {
    | Nullable.Value(profile) =>
      let value = profile->attribute(attr)
      let name =
        typeof(value) == #string && JsValue.isTruthy(value)
          ? asString(value)
          : Handles.sanitizeHandle(profile.handle, None, None)
      let prefix = switch props.prefix {
      | Some(prefix) if JsValue.isTruthy(prefix) => prefix
      | _ => ""
      }
      let text = prefix ++ DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
      <Ui.InlineLinkText label=text style numberOfLines=1.0 to={makeProfileLink(profile)}>
        <Ui.Text emoji=true style>{React.string(text)}</Ui.Text>
      </Ui.InlineLinkText>
    | _ =>
      <LoadingPlaceholder
        width={Number(80.0)}
        height={Number(8.0)}
        style={Style.Array([
          Ui.relative,
          Style.Object(dict{"top": JsValue.toUnknown(1.0), "left": JsValue.toUnknown(2.0)}),
        ])}
      />
    }
  }
})

let make = \"UserInfoText"
