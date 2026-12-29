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

let nsid: parsed => option<string>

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

let profileDetailed: ProfileModeration.view => source
let postView: RescriptAtproto.PostView.t => source
let listView: RescriptAtproto.Graph.listView => source
let starterPackView: RescriptAtproto.StarterPackView.t<ProfileModeration.view> => source
let generatorView: RescriptAtproto.FeedView.t => source
let statusView: LiveStatusTypes.status => source
let profileLinkView: (~uri: string, ~cid: string, ~url: string) => source
let fromRef: ref => source
let convo: (~convoId: string, ~did: string) => source
let convoMessage: (~view: messageView, ~convoId: string, ~message: DmLexicon.message) => source
