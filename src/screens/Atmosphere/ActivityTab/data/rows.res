module Types = ActivityRowTypes
module Content = AtmosphereContent
module Profile = ProfileModeration
module Mod = AtmosphereModeration
module Lex = LexiconBindings

type relatedInput = {collection: string, actor: string}
type strongRef = {uri: string}

type subject = {
  ref: strongRef,
  view: unknown,
  bskyPostView?: RescriptAtproto.PostView.t,
}

type activity = {
  ref: strongRef,
  collection: string,
  indexedAt: string,
  actor: string,
  subject: subject,
  relatedActivity?: array<relatedInput>,
}

type actorGroup = {
  collection: string,
  indexedAt: string,
  actor: string,
  subjects: array<subject>,
  activities: array<{ref: strongRef, subject: string}>,
}

type subjectGroup = {
  collection: string,
  indexedAt: string,
  subject: subject,
  activities: array<{ref: strongRef, actor: string}>,
}

type timelinePage = {feed: array<unknown>, relatedViews: array<unknown>}
type profiles = Map.t<string, Profile.view>

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "getAtmosphereTimelineV2"))
external activitySchema: Lex.schema<activity> = "activityItem"

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "getAtmosphereTimelineV2"))
external actorGroupSchema: Lex.schema<actorGroup> = "activityActorGroup"

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "getAtmosphereTimelineV2"))
external subjectGroupSchema: Lex.schema<subjectGroup> = "activitySubjectGroup"

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external livestreamSchema: Lex.schema<Content.livestreamView> = "viewLivestream"

type externalLink = {
  uri: string,
  thumb: Nullable.t<string>,
  associatedRefs?: array<strongRef>,
}

type externalView = {@as("external") externalData: externalLink}

@module("#/lexicons") @scope(("app", "bsky", "embed", "external"))
external externalSchema: Lex.schema<externalView> = "view"

type entry = Single(activity) | ActorGroup(actorGroup) | SubjectGroup(subjectGroup) | Unsupported

let parseEntry = raw =>
  switch Lex.asType(activitySchema, raw) {
  | Nullable.Value(activity) => Single(activity)
  | _ =>
    switch Lex.asType(actorGroupSchema, raw) {
    | Nullable.Value(group) => ActorGroup(group)
    | _ =>
      switch Lex.asType(subjectGroupSchema, raw) {
      | Nullable.Value(group) => SubjectGroup(group)
      | _ => Unsupported
      }
    }
  }

let parseCollection = raw =>
  switch raw {
  | "site.standard.document" => Some(#"site.standard.document")
  | "site.standard.graph.recommend" => Some(#"site.standard.graph.recommend")
  | "site.standard.graph.subscription" => Some(#"site.standard.graph.subscription")
  | "social.grain.gallery" => Some(#"social.grain.gallery")
  | "place.stream.livestream" => Some(#"place.stream.livestream")
  | _ => None
  }

let toViewContent = raw =>
  switch Lex.asType(Content.articleSchema, raw) {
  | Nullable.Value(view) => Some(Content.Article({view: view}))
  | _ =>
    switch Lex.asType(Content.publicationSchema, raw) {
    | Nullable.Value(view) => Some(Content.Publication({view: view}))
    | _ =>
      switch Lex.asType(Content.gallerySchema, raw) {
      | Nullable.Value(view) =>
        if (
          Option.isSome(Content.getGalleryImage(view)) &&
          Option.isSome(Content.getAssociatedProfile(view.associatedProfiles))
        ) {
          Some(Content.Gallery({view: view}))
        } else {
          None
        }
      | _ =>
        switch Lex.asType(livestreamSchema, raw) {
        | Nullable.Value(view) => Some(Content.Livestream({view: view}))
        | _ => None
        }
      }
    }
  }

let toContent = (collection: Types.collection, raw) =>
  switch (collection, toViewContent(raw)) {
  | (
    #"site.standard.document" | #"site.standard.graph.recommend",
    Some(Content.Article(_) as content),
  )
  | (#"site.standard.graph.subscription", Some(Content.Publication(_) as content))
  | (#"social.grain.gallery", Some(Content.Gallery(_) as content))
  | (#"place.stream.livestream", Some(Content.Livestream(_) as content)) =>
    Some(content)
  | _ => None
  }

// Borrow only an external card that actually references this article, and
// apply the linked post's media moderation only when the image changes.
type withImage = {content: Content.content, imagePost?: RescriptAtproto.PostView.t}

let withPostImage = (content, subject: subject): withImage =>
  switch (content, subject.bskyPostView) {
  | (Content.Article({view}), Some(post)) =>
    switch Lex.asType(externalSchema, RescriptAtproto.PostView.embed(post)) {
    | Nullable.Value({externalData})
      if externalData.associatedRefs->Option.mapOr(false, refs =>
        refs->Array.some(ref => ref.uri === subject.ref.uri)
      ) =>
      let next = PublicationUtils.withPostLinkThumb(
        view,
        {thumb: externalData.thumb, uri: externalData.uri},
      )
      if next === view {
        {content: content}
      } else {
        {content: Content.Article({view: next}), imagePost: post}
      }
    | _ => {content: content}
    }
  | _ => {content: content}
  }

let moderateActivity = (content, actor, opts, imagePost) => {
  let decision = Profile.merge([
    Some(Mod.moderateAtmosphereContent(content, opts)),
    actor->Option.map(actor => Profile.moderate(actor, opts)),
  ])
  Profile.mergeUi([
    Some(Profile.ui(decision, "contentList")),
    Some(Profile.ui(decision, "contentMedia")),
    imagePost->Option.map(post =>
      PostModeration.moderatePost(post, opts)->Profile.ui("contentMedia")
    ),
  ])
}

let distinct = values => values->Set.fromArray->Set.toArray

let visibleActors = (dids, profiles, opts) =>
  dids->Array.filterMap(did =>
    switch Map.get(profiles, did) {
    | Some(actor) if !Mod.isActorHidden(actor, opts) => Some(actor)
    | _ => None
    }
  )

let toRelatedActivity = (activities: array<relatedInput>, profiles, opts) => {
  let actorDids =
    activities
    ->Array.filter(activity => activity.collection === "site.standard.graph.recommend")
    ->Array.map(activity => activity.actor)
    ->distinct
  let actors = visibleActors(actorDids, profiles, opts)
  Array.length(actors) === 0
    ? []
    : [
        {
          Types.collection: #"site.standard.graph.recommend",
          actors,
          actorCount: Array.length(actorDids),
        },
      ]
}

type rowInput = {
  key: string,
  collection: string,
  actor: option<Profile.view>,
  actors?: array<Profile.view>,
  otherActorCount: int,
  activityCount: int,
  grouping: Types.grouping,
  subjectUris?: array<string>,
  indexedAt: string,
  subject: subject,
  related: array<Types.related>,
}

// Unsupported data remains a visible warning; moderation-hidden cards are
// the only rows deliberately dropped.
let toCardRow = (
  opts,
  {
    key,
    collection,
    actor,
    ?actors,
    otherActorCount,
    activityCount,
    grouping,
    ?subjectUris,
    indexedAt,
    subject,
    related,
  }: rowInput,
): option<Types.row> =>
  switch parseCollection(collection) {
  | None => Some(Types.Warning({key, reason: #"unsupported-entry"}))
  | Some(collection) =>
    switch actor {
    | None => Some(Types.Warning({key, reason: #"missing-actor"}))
    | Some(actor) =>
      switch toContent(collection, subject.view) {
      | None => Some(Types.Warning({key, reason: #"unexpected-content"}))
      | Some(content) =>
        let {content, ?imagePost} = withPostImage(content, subject)
        let moderation = moderateActivity(content, Some(actor), opts, imagePost)
        if Mod.isModerationHidden(moderation) {
          None
        } else {
          Some(
            Types.Card({
              key,
              collection,
              actor,
              actors: actors->Option.getOr([actor]),
              content,
              moderation,
              otherActorCount,
              activityCount,
              grouping,
              ?subjectUris,
              indexedAt,
              related,
            }),
          )
        }
      }
    }
  }

type candidate = {row: Types.row, uri: string, content: Content.content, moderation: Profile.ui}

let toActivityRow = (raw, fallbackKey, profiles: profiles, opts) =>
  switch parseEntry(raw) {
  | Single(entry) =>
    toCardRow(
      opts,
      {
        key: entry.ref.uri,
        collection: entry.collection,
        actor: Map.get(profiles, entry.actor),
        otherActorCount: 0,
        activityCount: 1,
        grouping: #single,
        indexedAt: entry.indexedAt,
        subject: entry.subject,
        related: toRelatedActivity(entry.relatedActivity->Option.getOr([]), profiles, opts),
      },
    )
  | ActorGroup(entry) =>
    let subjectUris = Array.map(entry.activities, activity => activity.subject)->distinct
    let rows = Array.map(entry.subjects, subject =>
      toCardRow(
        opts,
        {
          key: (entry.activities[0]->Option.getOrThrow).ref.uri,
          collection: entry.collection,
          actor: Map.get(profiles, entry.actor),
          otherActorCount: 0,
          activityCount: Array.length(entry.activities),
          grouping: #actorGroup,
          subjectUris,
          indexedAt: entry.indexedAt,
          subject,
          related: [],
        },
      )
    )
    let cards = Array.filterMapWithIndex(rows, (row, index) =>
      switch row {
      | Some(Types.Card({content, moderation}) as row) =>
        Some({row, uri: (entry.subjects[index]->Option.getOrThrow).ref.uri, content, moderation})
      | _ => None
      }
    )
    switch cards->Array.get(0) {
    | None => rows->Array.get(0)->Option.flatMap(x => x)
    | Some(first)
      if Array.length(subjectUris) < 2 || entry.collection === "place.stream.livestream" =>
      Some(first.row)
    | Some(_) =>
      let sorted = SortGroupItems.sortGroupItemsBy(
        cards,
        card => {SortGroupItems.content: card.content, moderation: card.moderation},
        opts,
      )
      let groupItems = Array.map(sorted, card => {
        Types.uri: card.uri,
        content: card.content,
        moderation: card.moderation,
      })
      switch (sorted[0]->Option.getOrThrow).row {
      | Types.Card(card) => Some(Types.Card({...card, groupItems}))
      | Warning(_) => None
      }
    }
  | SubjectGroup(entry) =>
    let actorDids = Array.map(entry.activities, activity => activity.actor)->distinct
    let visible = visibleActors(actorDids, profiles, opts)
    let lead = switch visible->Array.get(0) {
    | Some(actor) => Some(actor)
    | None => Map.get(profiles, actorDids[0]->Option.getOrThrow)
    }
    toCardRow(
      opts,
      {
        key: (entry.activities[0]->Option.getOrThrow).ref.uri,
        collection: entry.collection,
        actor: lead,
        actors: ?(Array.length(visible) > 0 ? Some(visible) : None),
        otherActorCount: Array.length(actorDids) - 1,
        activityCount: 1,
        grouping: #subjectGroup,
        indexedAt: entry.indexedAt,
        subject: entry.subject,
        related: [],
      },
    )
  | Unsupported => Some(Types.Warning({key: fallbackKey, reason: #"unsupported-entry"}))
  }

let toActivityRows = ({feed, relatedViews}: timelinePage, pageIndex, opts) => {
  let profiles = Map.make()
  for raw of Array.asIterable(relatedViews) {
    switch Lex.asType(Content.profileSchema, raw) {
    | Nullable.Value(profile) => Map.set(profiles, Profile.did(profile), profile)->ignore
    | _ => ()
    }
  }
  Array.filterMapWithIndex(feed, (entry, index) =>
    toActivityRow(
      entry,
      `unsupported:${Int.toString(pageIndex)}:${Int.toString(index)}`,
      profiles,
      opts,
    )
  )
}
