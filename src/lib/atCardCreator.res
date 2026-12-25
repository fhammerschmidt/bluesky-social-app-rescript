module JsObject = Bindings.JsObject
module JsValue = Bindings.JsValue

// The SDK keeps extension fields on the original raw external object.
// Only a valid publisher-supplied DID adds or replaces this field.
let withCreator = (external_: dict<unknown>, creator) =>
  switch creator {
  | Some(creator) if RescriptAtproto.Identifiers.isValidDid(creator) =>
    dict{...external_, "creator": JsValue.toUnknown(creator)}
  | _ => external_
  }

let isObject = value => typeof(value) == #object && JsValue.isTruthy(value)
@get_index external creatorOption: (unknown, string) => option<string> = ""

let getEmbedCreator = (record: unknown, uri) => {
  if !isObject(record) {
    None
  } else {
    let embed = JsObject.get(record, "embed")
    if !isObject(embed) {
      None
    } else {
      let embed =
        JsObject.get(embed, "$type") === JsValue.toUnknown("app.bsky.embed.recordWithMedia")
          ? JsObject.get(embed, "media")
          : embed
      if (
        !isObject(embed) ||
        JsObject.get(embed, "$type") !== JsValue.toUnknown("app.bsky.embed.external")
      ) {
        None
      } else {
        let external_ = JsObject.get(embed, "external")
        if !isObject(external_) || JsObject.get(external_, "uri") !== JsValue.toUnknown(uri) {
          None
        } else {
          RescriptAtproto.Identifiers.isValidDidUnknown(JsObject.get(external_, "creator"))
            ? creatorOption(external_, "creator")
            : None
        }
      }
    }
  }
}
