module State = ConvoStateTypes
module Post = RescriptAtproto.PostView

type postArgs = {uri: string}

type context = {
  appviewClient: RescriptAtproto.Client.t,
  convoState: State.activeState,
  getPost: postArgs => promise<option<Post.t>>,
  getJoinLinkPreview: JoinLinks.singleArgs => promise<option<unknown>>,
  hasSession: bool,
  accountDid: option<string>,
  analytics: PostUi.analytics,
  beforeSend: unit => unit,
}

type errorDetails = {error: JsPromise.reason}

@module("#/logger") @scope("logger")
external logError: (string, errorDetails) => unit = "error"

type recordRef = {uri: string, cid: string}

@tag("$type")
type inputEmbed =
  | @as("app.bsky.embed.record") Record({record: recordRef})
  | @as("chat.bsky.embed.joinLink") JoinLink({code: string})

type sharedPost = {uri: string, authorDid: string, source: option<ComposerEmbedUi.shareSource>}

let stripLinkFacet = (rt: ref<SdkRichText.t>, predicate) => {
  let linkFacet =
    rt.contents
    ->SdkRichText.facets
    ->Option.flatMap(facets =>
      facets->Array.find(facet =>
        facet.features->Array.some(
          feature =>
            switch LexiconBindings.asType(LexiconBindings.link, feature) {
            | Nullable.Value(link) => predicate(link.uri->RescriptAtproto.Identifiers.uriToString)
            | _ => false
            },
        )
      )
    )
  switch linkFacet {
  | Some(facet) =>
    if (
      facet.index.byteStart === 0.0 ||
        facet.index.byteEnd ===
          rt.contents->SdkRichText.unicodeText->SdkRichText.unicodeGraphemeLength
    ) {
      rt.contents->SdkRichText.delete(facet.index.byteStart, facet.index.byteEnd)->ignore
    }
    rt := SdkRichText.makeTextWithOptions(
      {text: rt.contents->SdkRichText.text->String.trim},
      {cleanNewlines: true},
    )
  | None => ()
  }
}

let send = async (context: context, text, embedState, reply: option<State.message>) => {
  let rt = ref(SdkRichText.makeTextWithOptions({text: text->String.trimEnd}, {cleanNewlines: true}))
  // Detect un-resolved links before removing a leading/trailing embedded link.
  rt.contents->SdkRichText.detectFacetsWithoutResolution
  let embed: ref<option<inputEmbed>> = ref(None)
  let embedView: ref<option<State.optimisticEmbed>> = ref(None)
  let sharedPost: ref<option<sharedPost>> = ref(None)

  switch embedState {
  | Some(MessageInputEmbed.Post({uri, ?fromShareMenu, ?shareSource})) =>
    await NativeControl.createPreparedAwaitRecovery(
      () => (),
      _ => None,
      (_, _) => (),
      () => context.getPost({uri: uri}),
      (_, post) =>
        switch post {
        | None => ()
        | Some(post) =>
          embed := Some(Record({record: {uri: Post.uri(post), cid: Post.cid(post)}}))
          embedView := Some(
            RecordEmbed({
              record: PostgateEmbeds.createEmbedViewRecordFromPost(post)->JsValue.toUnknown,
            }),
          )
          if fromShareMenu === Some(true) {
            sharedPost := Some({
              uri: Post.uri(post),
              authorDid: Post.authorDid(post),
              source: shareSource,
            })
          }
          stripLinkFacet(rt, uri =>
            if UrlHelpers.isBskyPostUrl(uri) {
              let rkey =
                UrlHelpers.convertBskyAppUrlIfNeeded(uri)
                ->String.split("/")
                ->Array.filter(s => s !== "")
                ->Array.get(3)
                ->Option.getOr("undefined")
              Post.uri(post)->String.endsWith(rkey)
            } else {
              false
            }
          )
        },
      (_, error) => logError("Failed to get post as quote for DM", {error: error}),
    )()
  | Some(Invite({code})) =>
    embed := Some(JoinLink({code: code}))
    switch await context.getJoinLinkPreview({code, hasSession: context.hasSession}) {
    | Some(joinLinkPreview) => embedView := Some(JoinLinkEmbed({joinLinkPreview: joinLinkPreview}))
    | None => ()
    }
    stripLinkFacet(rt, uri => UrlHelpers.getChatInviteCodeFromUrl(uri) === Some(code))
  | None => ()
  }

  let replyTo = reply->Option.map(message => {State.messageId: message.id})
  (await rt.contents->SdkRichText.detectFacets(context.appviewClient))->ignore
  let rt = rt.contents->RichTextManip.shortenLinks->RichTextManip.stripInvalidMentions
  context.beforeSend()
  context.convoState.sendMessage(
    {
      text: rt->SdkRichText.text,
      facets: ?(rt->SdkRichText.facets),
      embed: ?(embed.contents->Option.map(JsValue.toUnknown)),
      ?replyTo,
    },
    embedView.contents,
    reply,
  )
  let convo = context.convoState.convo
  let isGroup = convo.kind === #group
  switch sharedPost.contents {
  | Some(post) =>
    context.analytics->PostUi.metric(
      "share:dm:send",
      dict{
        "uri": JsValue.toUnknown(post.uri),
        "authorDid": JsValue.toUnknown(post.authorDid),
        "source": JsValue.toUnknown(post.source),
        "convoId": JsValue.toUnknown(convo.view.id),
        "isGroup": JsValue.toUnknown(isGroup),
      },
    )
  | None => ()
  }
  if replyTo->Option.isSome {
    context.analytics->PostUi.metric(
      "chat:message:reply:send",
      dict{
        "convoId": JsValue.toUnknown(convo.view.id),
        "isGroup": JsValue.toUnknown(isGroup),
      },
    )
  }
  if isGroup {
    let ownerDid = convo.primaryMember->Option.map(ProfileModeration.did)
    context.analytics->PostUi.metric(
      "groupchat:message:send",
      dict{
        "convoId": JsValue.toUnknown(convo.view.id),
        "isOwner": JsValue.toUnknown(ownerDid === context.accountDid),
      },
    )
  }
  switch embedView.contents {
  | Some(JoinLinkEmbed({joinLinkPreview})) =>
    switch LexiconBindings.asType(GroupChatQueryTypes.activePreviewSchema, joinLinkPreview) {
    | Nullable.Value(preview) =>
      context.analytics->PostUi.metric(
        "groupchat:inviteLink:shared",
        dict{
          "convoId": JsValue.toUnknown(preview.convoId),
          "method": JsValue.toUnknown("dm"),
        },
      )
    | _ => ()
    }
  | _ => ()
  }
}
