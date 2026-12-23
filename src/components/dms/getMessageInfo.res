module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Lex = LexiconBindings
module Dm = DmLexicon

type messageInfo = {
  message: Null.t<string>,
  sentAt: string,
  reportableMessage: option<Dm.message>,
  isBlockedMessage: bool,
}

type blockedInput = {
  did: option<string>,
  members: array<Profile.view>,
  primaryProfile?: Profile.view,
}

type input = {
  convo: Dm.convo,
  currentAccountDid: option<string>,
  primaryProfile?: Profile.view,
  i18n: Lingui.i18n,
}

// Prefer the shadowed primary profile so optimistic blocks are visible immediately.
let isDidBlockedInConvo = (props: blockedInput) => {
  switch props.did {
  | Some(did) if JsValue.isTruthy(did) =>
    switch props.primaryProfile {
    | Some(profile) if JsValue.isTruthy(profile) && profile->Profile.did == did =>
      BlockedAndMuted.isBlockedOrBlocking(profile)
    | _ =>
      props.members
      ->Array.find(member => member->Profile.did == did)
      ->Option.map(BlockedAndMuted.isBlockedOrBlocking)
      ->Option.getOr(false)
    }
  | _ => false
  }
}

let senderDid = (sender: Nullable.t<Dm.sender>) => sender->Nullable.toOption->Option.map(s => s.did)

let displayName = (members, did) =>
  members
  ->Array.find(member => Some(member->Profile.did) === did)
  ->Option.map(member =>
    CreateSanitizedDisplayName.createSanitizedDisplayName(member, None, Nullable.undefined)
  )

let getMessageInfo = (props: input) =>
  switch Lex.asType(Dm.messageView, props.convo.lastMessage) {
  | Nullable.Value(lastMessage) =>
    let senderDid = senderDid(lastMessage.sender)
    let isFromMe = senderDid === props.currentAccountDid
    let name = displayName(props.convo.members, senderDid)
    let isGroup = Lex.isType(Dm.groupConvo, props.convo.kind)
    let reportableMessage = isFromMe ? None : Some(lastMessage)
    let isBlockedMessage = isDidBlockedInConvo({
      did: senderDid,
      members: props.convo.members,
      primaryProfile: ?props.primaryProfile,
    })
    let translate = desc => props.i18n->Lingui.translate(desc)
    let prefix = message =>
      if isFromMe {
        translate(
          Lingui.msg({
            message: Lingui.macroTemplate`You: ${Lingui.Text(message)}`,
            comment: "When the last message in a chat was made by you.",
          }),
        )
      } else {
        switch name {
        | Some(name) if isGroup && JsValue.isTruthy(name) =>
          translate(
            Lingui.msg({
              message: Lingui.macroTemplate`${Lingui.Text(name)}: ${Lingui.Text(message)}`,
              comment: "When the last message in a group chat came from someone other than you.",
            }),
          )
        | _ => message
        }
      }
    let message = if JsValue.isTruthy(lastMessage.text) {
      Null.make(prefix(lastMessage.text))
    } else {
      switch lastMessage.embed {
      | Nullable.Value(embed) if JsValue.isTruthy(embed) =>
        let defaultEmbeddedContentMessage = translate(
          Lingui.msg({message: "(contains embedded content)"}),
        )
        let summary = switch Lex.asType(Dm.recordEmbed, embed) {
        | Nullable.Value(embed) if JsValue.isTruthy(embed) =>
          switch Lex.asType(Dm.recordView, embed.record) {
          | Nullable.Value(record) =>
            UrlHelpers.postUriToRelativePath(
              record.uri,
              Nullable.make({UrlHelpers.handle: Nullable.make(record.author.handle)}),
            )
            ->Option.filter(JsValue.isTruthy)
            ->Option.map(UrlHelpers.toBskyAppUrl)
            ->Option.filter(JsValue.isTruthy)
            ->Option.map(UrlHelpers.toShortUrl)
            ->Option.getOr(defaultEmbeddedContentMessage)
          | _ => defaultEmbeddedContentMessage
          }
        | _ =>
          Lex.isType(Dm.joinLink, embed)
            ? translate(Lingui.msg({message: "(chat invite link)"}))
            : defaultEmbeddedContentMessage
        }
        Null.make(prefix(summary))
      | _ => Null.null
      }
    }
    Null.make({message, sentAt: lastMessage.sentAt, reportableMessage, isBlockedMessage})
  | _ => Null.null
  }
