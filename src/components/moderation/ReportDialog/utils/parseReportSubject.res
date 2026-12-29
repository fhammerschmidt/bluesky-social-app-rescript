module AtUri = RescriptAtproto.AtUri
module Lex = LexiconBindings

// These are schema-guarded projections of the original SDK value, not a
// reconstructed or revalidated object.
@get external uri: ReportSubject.source => string = "uri"
@get external cid: ReportSubject.source => string = "cid"
@get external did: ReportSubject.source => string = "did"
@get external record: ReportSubject.source => unknown = "record"
@get external embed: ReportSubject.source => unknown = "embed"
@get external convoId: ReportSubject.source => string = "convoId"

@get
external associatedRefs: ReportSubject.source => Nullable.t<array<SdkModeration.strongRef>> =
  "associatedRefs"

type convoMessageTag = {@as("type") kind: [#convoMessage]}

@val @scope("Object")
external prependType: (convoMessageTag, ReportSubject.source) => ReportSubject.parsed = "assign"

external fromMessageFields: dict<unknown> => ReportSubject.parsed = "%identity"

let convoMessage = (subject: ReportSubject.source) => {
  let tag: convoMessageTag = {kind: #convoMessage}
  if AppEnv.isWeb {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, tag)
    JsObject.copyOwnEnumerableTo(target, subject)
    fromMessageFields(target)
  } else {
    prependType(tag, subject)
  }
}

@module("#/lexicons") @scope(("site", "standard", "document"))
external articleType: string = "$type"

@module("#/lexicons") @scope(("site", "standard", "publication"))
external publicationType: string = "$type"

@module("#/lexicons") @scope(("social", "grain", "photo")) external photoType: string = "$type"
@module("#/lexicons") @scope(("social", "grain", "gallery")) external galleryType: string = "$type"

@module("#/lexicons") @scope(("place", "stream", "livestream"))
external livestreamType: string = "$type"

let recordSubject = (nsid, uri, cid): ReportSubject.parsed =>
  switch nsid {
  | value if value === articleType => Article({uri, cid, nsid})
  | value if value === publicationType => Publication({uri, cid, nsid})
  | value if value === photoType => Photo({uri, cid, nsid})
  | value if value === galleryType => Gallery({uri, cid, nsid})
  | value if value === livestreamType => Livestream({uri, cid, nsid})
  | _ => Record({uri, cid, nsid})
  }

type parsedRef = {reference: SdkModeration.strongRef, parsedSubject: ReportSubject.parsed}

let parseRecordRef = value => {
  let? Some(reference) = Lex.asMatch(Lex.strongRef, value)->Nullable.toOption
  switch AtUri.parseAtUriString(reference.uri) {
  | Parsed({value: {collection, rkey}}) if collection !== "" && rkey !== "" =>
    Some({reference, parsedSubject: recordSubject(collection, reference.uri, reference.cid)})
  | _ => None
  }
}

type target = {subject: ReportSubject.ref, parsedSubject: ReportSubject.parsed}

// Keep the first valid reference per URI, in response order.
let getAssociatedReportSubjects = refs => {
  let targets: array<target> = []
  let seen = Set.make()
  for ref of Array.asIterable(refs->Nullable.toOption->Option.getOr([])) {
    switch parseRecordRef(ref) {
    | Some({reference, parsedSubject}) if !(seen->Set.has(reference.uri)) =>
      seen->Set.add(reference.uri)
      targets
      ->Array.push({
        subject: {tag: #"com.atproto.repo.strongRef", uri: reference.uri, cid: reference.cid},
        parsedSubject,
      })
      ->ignore
    | _ => ()
    }
  }
  targets
}

let postSubject = subject => {
  let record = record(subject)
  let embed = Post.parseEmbed(embed(subject))
  let? Some(record) = Lex.asType(Lex.feedPostRecord, record)->Nullable.toOption
  let (image, video, link) = switch embed {
  | Images(_) | Gallery(_) | PostWithMedia({media: Images(_) | Gallery(_)}) => (true, false, false)
  | Video(_) | PostWithMedia({media: Video(_)}) => (false, true, false)
  | Link(_) | PostWithMedia({media: Link(_)}) => (false, false, true)
  | _ => (false, false, false)
  }
  let quote = switch embed {
  | Post(_) | PostWithMedia({view: Post(_) | PostWithMedia(_)}) => true
  | _ => false
  }
  Some(
    ReportSubject.Post({
      uri: uri(subject),
      cid: cid(subject),
      nsid: "app.bsky.feed.post",
      attributes: {
        reply: JsValue.isTruthy(RescriptAtproto.PostRecord.reply(record)),
        image,
        video,
        link,
        quote,
      },
    }),
  )
}

let parseReportSubject = (subject: ReportSubject.source): option<ReportSubject.parsed> =>
  if !JsValue.isTruthy(subject) {
    None
  } else if JsObject.hasProperty(subject, "convoId") {
    Some(
      if JsObject.hasProperty(subject, "message") {
        convoMessage(subject)
      } else {
        Convo({convoId: convoId(subject), did: did(subject)})
      },
    )
  } else {
    switch () {
    | _
      if Lex.isType(Lex.profileViewBasic, subject) ||
      Lex.isType(Lex.profileView, subject) ||
      Lex.isType(Lex.profileViewDetailed, subject) =>
      Some(Account({did: did(subject), nsid: "app.bsky.actor.profile"}))
    | _ if Lex.isType(Lex.statusView, subject) =>
      let uri = uri(subject)
      let cid = cid(subject)
      JsValue.isTruthy(uri) && JsValue.isTruthy(cid)
        ? Some(Status({uri, cid, nsid: "app.bsky.actor.status"}))
        : None
    | _ if Lex.isType(Lex.listView, subject) =>
      Some(List({uri: uri(subject), cid: cid(subject), nsid: "app.bsky.graph.list"}))
    | _ if Lex.isType(Lex.generatorView, subject) =>
      Some(Feed({uri: uri(subject), cid: cid(subject), nsid: "app.bsky.feed.generator"}))
    | _ if Lex.isType(Lex.starterPackView, subject) =>
      Some(StarterPack({uri: uri(subject), cid: cid(subject), nsid: "app.bsky.graph.starterPack"}))
    | _ if Lex.isType(Lex.profileLinkView, subject) =>
      Some(ProfileLink({uri: uri(subject), cid: cid(subject), nsid: "app.bsky.actor.link"}))
    | _ if Lex.isType(Lex.strongRef, subject) =>
      parseRecordRef(subject)->Option.map(({parsedSubject}) => parsedSubject)
    | _
      if Lex.isType(Lex.articleExternalView, subject) ||
      Lex.isType(Lex.galleryExternalView, subject) =>
      associatedRefs(subject)
      ->getAssociatedReportSubjects
      ->Array.get(0)
      ->Option.map(({parsedSubject}) => parsedSubject)
    | _ if Lex.isType(Lex.postView, subject) => postSubject(subject)
    | _ => None
    }
  }
