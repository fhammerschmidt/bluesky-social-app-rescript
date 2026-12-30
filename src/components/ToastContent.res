let duration = 3000.0

let render = (content, id, kind, outer) =>
  if typeof(content) == #string {
    <ToastPresentation.ConfigView id kind>
      {React.jsx(
        outer,
        {
          ToastTypes.children: <>
            <ToastPresentation.IconView />
            <ToastPresentation.TextView>{content}</ToastPresentation.TextView>
          </>,
        },
      )}
    </ToastPresentation.ConfigView>
  } else if React.isValidElement(content) {
    <ToastPresentation.ConfigView id kind>{content}</ToastPresentation.ConfigView>
  } else {
    JsExn.throw(
      JsError.make(`Toast can be a string or a React element, got ${(typeof(content) :> string)}`),
    )
  }

@get @return(nullable) external durationOverride: dict<unknown> => option<float> = "duration"

let options = (fields, id, ~web) => {
  if web {
    Dict.set(fields, "unstyled", JsValue.toUnknown(true))
  }
  Dict.set(fields, "id", JsValue.toUnknown(id))
  Dict.set(fields, "duration", JsValue.toUnknown(durationOverride(fields)->Option.getOr(duration)))
  fields
}
