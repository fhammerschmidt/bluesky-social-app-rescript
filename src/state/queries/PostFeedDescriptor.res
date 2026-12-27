// Descriptors are stored as strings in TanStack's public keys. Parse only the
// internal source selection, keeping the existing prefix/fallback behavior.
type descriptor =
  | Following
  | DefaultFollowing
  | Author({actor: string, filter: option<string>})
  | Likes(string)
  | Custom(string)
  | List(string)
  | Posts(array<string>)
  | Demo

let parse = feedDesc =>
  switch feedDesc {
  | "following" => Following
  | "demo" => Demo
  | _ if feedDesc->String.startsWith("author") =>
    let parts = feedDesc->String.split("|")
    Author({actor: parts->Array.getUnsafe(1), filter: parts->Array.get(2)})
  | _ if feedDesc->String.startsWith("likes") =>
    Likes(feedDesc->String.split("|")->Array.getUnsafe(1))
  | _ if feedDesc->String.startsWith("feedgen") =>
    Custom(feedDesc->String.split("|")->Array.getUnsafe(1))
  | _ if feedDesc->String.startsWith("list") =>
    List(feedDesc->String.split("|")->Array.getUnsafe(1))
  | _ if feedDesc->String.startsWith("posts") =>
    Posts(
      feedDesc
      ->String.split("|")
      ->Array.getUnsafe(1)
      ->String.split(",")
      ->Array.filter(JsValue.isTruthy),
    )
  | _ => DefaultFollowing
  }

// Both feed pipelines share root-wide cache operations.
let root = "post-feed"
