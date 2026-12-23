module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Lex = LexiconBindings
module Dm = DmLexicon

type info = {message: string, createdAt: string, isBlocked: bool}

let getReactionInfo = (props: GetMessageInfo.input) =>
  switch Lex.asType(Dm.messageAndReactionView, props.convo.lastReaction) {
  | Nullable.Value({reaction, message: reactedTo}) =>
    let senderDid = Some(reaction.sender.did)
    let isFromMe = senderDid === props.currentAccountDid
    let name = GetMessageInfo.displayName(props.convo.members, senderDid)
    // Keep the preview hidden when either reactor or original sender is blocked.
    let isBlocked =
      GetMessageInfo.isDidBlockedInConvo({
        did: senderDid,
        members: props.convo.members,
        primaryProfile: ?props.primaryProfile,
      }) ||
      GetMessageInfo.isDidBlockedInConvo({
        did: GetMessageInfo.senderDid(reactedTo.sender),
        members: props.convo.members,
        primaryProfile: ?props.primaryProfile,
      })
    let translate = msg => props.i18n->Lingui.translate(msg)
    let lastMessageText = reactedTo.text
    let fallbackMessage = translate(
      Lingui.msg({
        message: "a message",
        comment: "If last message does not contain text, fall back to \"{user} reacted to {a message}\"",
      }),
    )
    let target = JsValue.isTruthy(lastMessageText) ? `"${lastMessageText}"` : fallbackMessage
    let message = if isFromMe {
      translate(Lingui.msgTag`You reacted ${Lingui.Text(reaction.value)} to ${Lingui.Text(target)}`)
    } else {
      switch name {
      | Some(name) if JsValue.isTruthy(name) =>
        translate(
          Lingui.msgTag`${Lingui.Text(name)} reacted ${Lingui.Text(
            reaction.value,
          )} to ${Lingui.Text(target)}`,
        )
      | _ =>
        translate(
          Lingui.msgTag`Someone reacted ${Lingui.Text(reaction.value)} to ${Lingui.Text(target)}`,
        )
      }
    }
    Null.make({message, createdAt: reaction.createdAt, isBlocked})
  | _ => Null.null
  }
