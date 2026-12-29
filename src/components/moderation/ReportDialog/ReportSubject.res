// The incoming union belongs to the SDK and legacy TypeScript callers. Its
// exact schema checks are in ParseReportSubject; the parsed value is closed.
type source

type messageView = [#convo | #message]
type reportMessage = {id: string, sender: DmLexicon.sender}
type attributes = {reply: bool, image: bool, video: bool, link: bool, quote: bool}

@tag("type")
type parsed =
  | @as("post") Post({uri: string, cid: string, nsid: string, attributes: attributes})
  | @as("status") Status({uri: string, cid: string, nsid: string})
  | @as("list") List({uri: string, cid: string, nsid: string})
  | @as("feed") Feed({uri: string, cid: string, nsid: string})
  | @as("starterPack") StarterPack({uri: string, cid: string, nsid: string})
  | @as("profileLink") ProfileLink({uri: string, cid: string, nsid: string})
  | @as("article") Article({uri: string, cid: string, nsid: string})
  | @as("photo") Photo({uri: string, cid: string, nsid: string})
  | @as("publication") Publication({uri: string, cid: string, nsid: string})
  | @as("gallery") Gallery({uri: string, cid: string, nsid: string})
  | @as("livestream") Livestream({uri: string, cid: string, nsid: string})
  | @as("record") Record({uri: string, cid: string, nsid: string})
  | @as("account") Account({did: string, nsid: string})
  | @as("convoMessage") ConvoMessage({view: messageView, convoId: string, message: reportMessage})
  | @as("convo") Convo({convoId: string, did: string})

type ref = {@as("$type") tag: [#"com.atproto.repo.strongRef"], uri: string, cid: string}

let nsid = (subject: parsed) =>
  switch subject {
  | Post({nsid})
  | Status({nsid})
  | List({nsid})
  | Feed({nsid})
  | StarterPack({nsid})
  | ProfileLink({nsid})
  | Article({nsid})
  | Photo({nsid})
  | Publication({nsid})
  | Gallery({nsid})
  | Livestream({nsid})
  | Record({nsid})
  | Account({nsid}) =>
    Some(nsid)
  | Convo(_) | ConvoMessage(_) => None
  }

type kind = [
  | #post
  | #status
  | #list
  | #feed
  | #starterPack
  | #profileLink
  | #article
  | #photo
  | #publication
  | #gallery
  | #livestream
  | #record
  | #account
  | #convoMessage
  | #convo
]

@get external kind: parsed => kind = "type"

// The profile menu tags its open SDK view before handing it to the report parser.
external fromProfile: ProfileModeration.view => source = "%identity"

let profileDetailed = profile =>
  fromProfile(
    ObjectSpread.copyUpdate(profile, () => {"$type": "app.bsky.actor.defs#profileViewDetailed"}),
  )

// The caller-facing SDK source constructors keep each existing shallow-copy
// boundary (including additional enumerable SDK fields and symbols) and the
// exact discriminator required by the original schema parser.
external fromPost: RescriptAtproto.PostView.t => source = "%identity"

let postView = post =>
  fromPost(JsObject.copyWithOverrides(post, {"$type": "app.bsky.feed.defs#postView"}))

external fromOpenFields: dict<unknown> => source = "%identity"

let listView = (list: RescriptAtproto.Graph.listView) =>
  fromOpenFields(
    dict{
      ...JsObject.omitOwnEnumerable(list, []),
      "$type": JsValue.toUnknown("app.bsky.graph.defs#listView"),
    },
  )

let starterPackView = (starterPack: RescriptAtproto.StarterPackView.t<ProfileModeration.view>) =>
  fromOpenFields(
    dict{
      ...JsObject.omitOwnEnumerable(starterPack, []),
      "$type": JsValue.toUnknown("app.bsky.graph.defs#starterPackView"),
    },
  )

external feedFields: RescriptAtproto.FeedView.t => dict<unknown> = "%identity"

let generatorView = view =>
  fromOpenFields(
    dict{...feedFields(view), "$type": JsValue.toUnknown("app.bsky.feed.defs#generatorView")},
  )

external statusFields: LiveStatusTypes.status => dict<unknown> = "%identity"

let statusView = status =>
  fromOpenFields(
    dict{...statusFields(status), "$type": JsValue.toUnknown("app.bsky.actor.defs#statusView")},
  )

type profileLinkView = {
  @as("$type") tag: [#"app.bsky.actor.defs#profileLinkView"],
  uri: string,
  cid: string,
  url: string,
}

external fromProfileLink: profileLinkView => source = "%identity"

let profileLinkView = (~uri, ~cid, ~url) =>
  fromProfileLink({tag: #"app.bsky.actor.defs#profileLinkView", uri, cid, url})

external fromRef: ref => source = "%identity"

type convoRef = {convoId: string, did: string}
external fromConvo: convoRef => source = "%identity"
let convo = (~convoId, ~did) => fromConvo({convoId, did})

type messageRef = {view: messageView, convoId: string, message: DmLexicon.message}
external fromConvoMessage: messageRef => source = "%identity"
let convoMessage = (~view, ~convoId, ~message) => fromConvoMessage({view, convoId, message})
