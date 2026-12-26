let getToggleGroupValues = settings => {
  let values = ref([])
  for setting of Array.asIterable(settings) {
    // The form's TS-facing settings are open at this boundary. Unknown tags
    // remain a no-op, while an unrestricted setting discards earlier entries.
    switch ThreadgateTypes.kind(setting) {
    | "everybody" | "nobody" =>
      values := []
      break
    | "followers" => values.contents->Array.push("followers")->ignore
    | "following" => values.contents->Array.push("following")->ignore
    | "mention" => values.contents->Array.push("mention")->ignore
    | "list" => values.contents->Array.push(`list:${ThreadgateTypes.listUri(setting)}`)->ignore
    | _ => ()
    }
  }
  values.contents
}
