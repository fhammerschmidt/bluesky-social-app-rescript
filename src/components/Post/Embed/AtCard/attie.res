let reportPath = /^\/@[^/]+\/pages\/[^/]+\/?$/

let isAttieUrl = uri =>
  switch uri {
  | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
    try {
      let url = Bindings.Url.make(uri)
      let hostname = Bindings.Url.hostname(url)
      Bindings.Url.protocol(url) == "https:" &&
        (hostname == "attie.site" ||
        hostname->String.endsWith(".attie.site") ||
        (hostname == "attie.ai" && reportPath->RegExp.test(Bindings.Url.pathname(url))))
    } catch {
    | _ => false
    }
  | _ => false
  }
