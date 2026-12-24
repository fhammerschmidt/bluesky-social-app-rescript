type inspected<'result> = {value: 'result}

@tag("kind")
type plan<'result, 'body> =
  | Immediate({value: 'result})
  | Request({
      fetch: unit => promise<Bindings.Fetch.response>,
      inspect: Bindings.Fetch.response => option<inspected<'result>>,
      finish: 'body => 'result,
      onError: Bindings.JsPromise.reason => 'result,
      cleanup: unit => unit,
    })

@module("./linkRequestNative")
external create: ((string, float, option<unit => unit>) => plan<'result, 'body>) => (
  string,
  option<float>,
  option<unit => unit>,
) => promise<'result> = "createLinkRequest"

@module("./linkRequestNative")
external createShort: (
  (string, float, option<unit => unit>) => plan<'result, 'body>
) => string => promise<'result> = "createLinkRequest"
