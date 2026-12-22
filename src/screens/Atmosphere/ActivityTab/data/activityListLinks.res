/** Keep activity paths below the 16 KiB limit of the bsky.app load balancer. */
let maxActivityListUris = 150

let makeActivityListLink = uris => {
  let list = uris->Array.slice(~start=0, ~end=maxActivityListUris)->Array.join(",")
  `/atmosphere/activity?uris=${encodeURIComponent(list)}`
}

let parseActivityListUris = uris =>
  try {
    uris->decodeURIComponent->String.split(",")->Array.filter(RescriptAtproto.AtUri.isValid)
  } catch {
  | _ => []
  }
