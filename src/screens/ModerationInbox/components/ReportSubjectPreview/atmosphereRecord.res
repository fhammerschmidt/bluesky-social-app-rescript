module Schema = LexiconBindings
module Inbox = InboxRecordSchemas

type result = {
  title: string,
  description: Nullable.t<string>,
  labels: Nullable.t<array<Schema.label>>,
}

let getAtmosphereRecord = (collection, record) =>
  switch collection {
  | "site.standard.document" =>
    switch Schema.asMatch(Inbox.document, record) {
    | Nullable.Value(record) =>
      Some({
        title: record.title,
        description: record.description,
        labels: Inbox.selfLabels(record.labels),
      })
    | _ => None
    }
  | "site.standard.publication" =>
    switch Schema.asMatch(Inbox.publication, record) {
    | Nullable.Value(record) =>
      Some({
        title: record.name,
        description: record.description,
        labels: Inbox.selfLabels(record.labels),
      })
    | _ => None
    }
  | "social.grain.gallery" =>
    switch Schema.asMatch(Inbox.gallery, record) {
    | Nullable.Value(record) =>
      Some({
        title: record.title,
        description: record.description,
        labels: Inbox.selfLabels(record.labels),
      })
    | _ => None
    }
  | "place.stream.livestream" =>
    switch Schema.asMatch(Inbox.livestream, record) {
    | Nullable.Value(record) =>
      Some({title: record.title, description: Nullable.undefined, labels: Nullable.undefined})
    | _ => None
    }
  | _ => None
  }
