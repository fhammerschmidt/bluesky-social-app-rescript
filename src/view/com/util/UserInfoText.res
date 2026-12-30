module Ui = RescriptUi
module Style = NativeStyle

type props = {
  did: string,
  attr?: string,
  loading?: string,
  failed?: string,
  prefix?: string,
  style: Style.t,
}

@get_index external attribute: (ProfileModeration.view, string) => unknown = ""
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
  let query = ProfileQueries.useProfileQuery({
    did: Some(props.did),
    staleTime: QueryTiming.staleForever,
  })
  let data = query->ReactQuery.fullDataObserved
  let style = props.style
  if query->ReactQuery.fullErrorFlagObserved {
    <Ui.Text style numberOfLines=1.0>{React.string(failed)}</Ui.Text>
  } else {
    switch data {
    | Nullable.Value(profile) =>
      let value = profile->attribute(attr)
      let name =
        typeof(value) == #string && JsValue.isTruthy(value)
          ? asString(value)
          : Handles.sanitizeHandle(ProfileModeration.handle(profile), None, None)
      let prefix = switch props.prefix {
      | Some(prefix) if JsValue.isTruthy(prefix) => prefix
      | _ => ""
      }
      let text = prefix ++ DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
      <Ui.InlineLinkText
        label=text style numberOfLines=1.0 to={PostUi.makeProfileLink(profile, [])}
      >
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
