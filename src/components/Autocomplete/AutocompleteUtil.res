let parseAutocompleteItemType = (kind: string): [#profile | #tag | #emoji] =>
  switch kind {
  | "mention" => #profile
  | "tag" => #tag
  | "emoji" => #emoji
  | _ => JsExn.throw(JsError.make("Unknown autocomplete item type: " ++ kind))
  }
