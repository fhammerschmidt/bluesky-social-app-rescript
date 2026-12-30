// The incoming union belongs to the SDK and legacy TypeScript callers. Its
// exact schema checks are in ParseReportSubject; the parsed value is closed.
type source

type messageView = [#convo | #message]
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
  | @as("convoMessage")
  ConvoMessage({view: messageView, convoId: string, message: ConvoStateTypes.message})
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
