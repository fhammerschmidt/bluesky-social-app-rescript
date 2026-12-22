let checkSafelink = async url => {
  let controller = Bindings.Abort.make()
  let timeout = Bindings.Timer.setTimeout(() => controller->Bindings.Abort.abort, 5000.0)
  try {
    let res = await Bindings.Fetch.fetch(
      `https://go.bsky.app/safelink/check?u=${encodeURIComponent(url)}`,
      {signal: controller->Bindings.Abort.signal},
    )
    if !(res->Bindings.Fetch.ok) {
      #none
    } else {
      switch await res->Bindings.Fetch.json {
      | JSON.Object(body) =>
        switch body->Dict.get("action") {
        | Some(JSON.String("block")) => #block
        | Some(JSON.String("warn")) => #warn
        | Some(JSON.String("whitelist")) => #whitelist
        | _ => #none
        }
      | _ => #none
      }
    }
  } catch {
  | _ => #none
  } finally {
    Bindings.Timer.clearTimeout(timeout)
  }
}
