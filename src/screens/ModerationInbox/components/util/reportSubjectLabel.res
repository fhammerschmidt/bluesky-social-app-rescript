module Types = InboxModerationTypes
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module AtUri = RescriptAtproto.AtUri
type options = {authorName?: string, starterPackName?: string}

let getReportSubjectLabel = (subject: Types.subject, options: option<options>) => {
  let {?authorName, ?starterPackName} = options->Option.getOr({})
  if Types.hasConvo(subject) {
    if Types.hasMessage(subject) {
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Direct message from ${authorName}`
        : Lingui.msgTag`Direct message`
    } else {
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Conversation with ${authorName}`
        : Lingui.msgTag`Conversation`
    }
  } else if (
    Types.hasUri(subject) &&
    typeof(Bindings.JsObject.get(JsValue.toUnknown(subject), "uri")) == #string &&
    AtUri.isUriString(Types.uri(subject), {strict: false})
  ) {
    switch AtUri.collection(AtUri.make(Types.uri(subject))) {
    | "app.bsky.feed.post" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Post by ${authorName}`
        : Lingui.msgTag`Post`
    | "app.bsky.actor.status" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Account status by ${authorName}`
        : Lingui.msgTag`Account status`
    | "place.stream.livestream" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Livestream by ${authorName}`
        : Lingui.msgTag`Livestream`
    | "site.standard.document" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Article by ${authorName}`
        : Lingui.msgTag`Article`
    | "site.standard.publication" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Publication by ${authorName}`
        : Lingui.msgTag`Publication`
    | "social.grain.gallery" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Gallery by ${authorName}`
        : Lingui.msgTag`Gallery`
    | "app.bsky.graph.list" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`List by ${authorName}`
        : Lingui.msgTag`List`
    | "app.bsky.feed.generator" =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Feed by ${authorName}`
        : Lingui.msgTag`Feed`
    | "app.bsky.graph.starterpack" =>
      JsValue.isTruthy(starterPackName)
        ? Lingui.optionalTextMsgTag`Starter Pack “${starterPackName}”`
        : Lingui.msgTag`Starter Pack`
    | _ =>
      JsValue.isTruthy(authorName)
        ? Lingui.optionalTextMsgTag`Content by ${authorName}`
        : Lingui.msgTag`Content`
    }
  } else if (
    Types.hasDid(subject) &&
    typeof(Bindings.JsObject.get(JsValue.toUnknown(subject), "did")) == #string
  ) {
    JsValue.isTruthy(authorName)
      ? Lingui.optionalTextMsgTag`Account ${authorName}`
      : Lingui.msgTag`Account unknown`
  } else {
    Lingui.msgTag`Content`
  }
}
