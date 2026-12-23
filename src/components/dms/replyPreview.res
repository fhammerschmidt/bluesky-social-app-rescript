module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Lex = LexiconBindings
module Dm = DmLexicon

type summary = External(string) | Post | Unknown
type preview = {text: string, subtle: bool}
@get_index external at: (array<unknown>, int) => unknown = ""

let summarizeReplyEmbed = embed =>
  switch Lex.asType(Dm.recordEmbed, embed) {
  | Nullable.Value(embed) =>
    switch Lex.asType(Dm.recordView, embed.record) {
    | Nullable.Value(record) =>
      let externalView =
        record.embeds
        ->Nullable.toOption
        ->Option.flatMap(embeds => Lex.asType(Dm.externalView, embeds->at(0))->Nullable.toOption)
      switch externalView {
      | Some(inner) => External(inner.external_.uri)
      | _ => Post
      }
    | _ => Unknown
    }
  | _ => Unknown
  }

// The original macro-based hook returns a fresh formatter on each render.
// Subtle previews are placeholders, not actual message text.
let useReplyPreviewText =
  @directive("'use no memo'") () => {
    let l = Lingui.useLingui().translate
    let placeholder = text => {text, subtle: true}
    (message: Dm.message) =>
      if JsValue.isTruthy(message.text->String.trim) {
        {text: message.text, subtle: false}
      } else {
        switch Lex.asType(Dm.joinLink, message.embed) {
        | Nullable.Value(embed) =>
          let joinLinkPreview = embed.joinLinkPreview
          switch Lex.asType(Dm.joinLinkPreview, joinLinkPreview) {
          | Nullable.Value(preview) => placeholder(`${UrlHelpers.bskyAppHost}/chat/${preview.code}`)
          | _ =>
            if Lex.isType(Dm.disabledJoinLinkPreview, joinLinkPreview) {
              placeholder(
                l(
                  Lingui.msg({
                    message: "(disabled chat invite link)",
                    comment: "A reply summary in chat",
                  }),
                ),
              )
            } else if Lex.isType(Dm.invalidJoinLinkPreview, joinLinkPreview) {
              placeholder(
                l(
                  Lingui.msg({
                    message: "(invalid chat invite link)",
                    comment: "A reply summary in chat",
                  }),
                ),
              )
            } else {
              placeholder(
                l(Lingui.msg({message: "(chat invite link)", comment: "A reply summary in chat"})),
              )
            }
          }
        | _ =>
          switch summarizeReplyEmbed(message.embed) {
          | External(uri) => placeholder(UrlHelpers.toShortUrl(uri))
          | Post =>
            placeholder(
              l(Lingui.msg({message: "(quoted post)", comment: "A reply summary in chat"})),
            )
          | Unknown =>
            placeholder(l(Lingui.msg({message: "(no text)", comment: "A reply summary in chat"})))
          }
        }
      }
  }
