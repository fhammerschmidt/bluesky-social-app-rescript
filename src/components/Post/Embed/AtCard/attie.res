let reportPath = /^\/@[^/]+\/pages\/[^/]+\/?$/

let isAttieUrl = uri =>
  switch uri {
  | Some(uri) if JsValue.isTruthy(uri) =>
    try {
      let url = Url.make(uri)
      let hostname = Url.hostname(url)
      Url.protocol(url) == "https:" &&
        (hostname == "attie.site" ||
        hostname->String.endsWith(".attie.site") ||
        (hostname == "attie.ai" && reportPath->RegExp.test(Url.pathname(url))))
    } catch {
    | _ => false
    }
  | _ => false
  }
