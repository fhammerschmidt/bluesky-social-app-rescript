let checkSafelink = async url => {
  let controller = Abort.make()
  let timeout = Timer.setTimeout(() => controller->Abort.abort, 5000.0)
  try {
    let res = await Fetch.fetch(
      `https://go.bsky.app/safelink/check?u=${encodeURIComponent(url)}`,
      {signal: controller->Abort.signal},
    )
    if !(res->Fetch.ok) {
      #none
    } else {
      switch await res->Fetch.json {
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
    Timer.clearTimeout(timeout)
  }
}
