let bskyTitle = (page, unreadCountLabel) => {
  let prefix = switch unreadCountLabel {
  | Some(label) if label !== "" => `(${label}) `
  | _ => ""
  }
  `${prefix}${page} — Bluesky`
}
