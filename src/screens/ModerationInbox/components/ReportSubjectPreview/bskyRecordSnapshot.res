module Schema = LexiconBindings
module Inbox = InboxRecordSchemas
module AtUri = RescriptAtproto.AtUri

@tag("kind")
type snapshot =
  | @as("post")
  Post({
      text: string,
      facets: Nullable.t<array<Bindings.RichText.facet>>,
      tags: Nullable.t<array<string>>,
      langs: Nullable.t<array<string>>,
      createdAt: string,
      labels: Nullable.t<array<Schema.label>>,
    })
  | @as("feed")
  Feed({
      name: string,
      description: Nullable.t<string>,
      createdAt: string,
      labels: Nullable.t<array<Schema.label>>,
    })
  | @as("list")
  List({
      name: string,
      description: Nullable.t<string>,
      createdAt: string,
      labels: Nullable.t<array<Schema.label>>,
    })
  | @as("starterPack")
  StarterPack({
      name: string,
      description: Nullable.t<string>,
      createdAt: string,
      labels: Nullable.t<array<Schema.label>>,
    })
  | @as("liveStatus") LiveStatus({createdAt: string, labels: Nullable.t<array<Schema.label>>})

let getBskyRecordSnapshot = (collection, record) =>
  switch collection {
  | "app.bsky.feed.post" =>
    switch Schema.asMatch(Inbox.post, record) {
    | Nullable.Value(post) if Bindings.JsValue.isTruthy(post.text) =>
      Some(
        Post({
          text: post.text,
          facets: post.facets,
          tags: post.tags,
          langs: post.langs,
          createdAt: post.createdAt,
          labels: Inbox.selfLabels(post.labels),
        }),
      )
    | _ => None
    }
  | "app.bsky.feed.generator" =>
    switch Schema.asMatch(Inbox.feed, record) {
    | Nullable.Value(feed) =>
      Some(
        Feed({
          name: feed.displayName,
          description: feed.description,
          createdAt: feed.createdAt,
          labels: Inbox.selfLabels(feed.labels),
        }),
      )
    | _ => None
    }
  | "app.bsky.graph.list" =>
    switch Schema.asMatch(Inbox.listRecord, record) {
    | Nullable.Value(list) =>
      Some(
        List({
          name: list.name,
          description: list.description,
          createdAt: list.createdAt,
          labels: Inbox.selfLabels(list.labels),
        }),
      )
    | _ => None
    }
  | "app.bsky.graph.starterpack" =>
    switch Schema.asMatch(Schema.starterPack, record) {
    | Nullable.Value(pack) =>
      Some(
        StarterPack({
          name: pack.name,
          description: pack.description,
          createdAt: pack.createdAt,
          labels: Nullable.undefined,
        }),
      )
    | _ => None
    }
  | "app.bsky.actor.status" =>
    switch Schema.asMatch(Schema.liveStatusRecord, record) {
    | Nullable.Value(status) if status.status == Inbox.liveValue =>
      Some(LiveStatus({createdAt: status.createdAt, labels: Nullable.undefined}))
    | _ => None
    }
  | _ => None
  }

type report = {subject: InboxModerationTypes.subject, record: unknown}

let canShowBskyRecordSnapshot = (uri, report) =>
  RescriptAtproto.Identifiers.isValidDid(AtUri.host(uri)) &&
  Schema.matches(Inbox.strongRef, report.subject) &&
  Bindings.JsValue.isTruthy(getBskyRecordSnapshot(AtUri.collection(uri), report.record))
