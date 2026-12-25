// Generic structural views of the graph lexicon. Keep API values opaque and
// expose only the fields used by consumers, without copying the SDK records.
type listView
type listItemView
type listMemberSubject
@get external listUri: listView => string = "uri"
@get external listItemUri: listItemView => string = "uri"
@get external listItemSubject: listItemView => listMemberSubject = "subject"
@get external subjectDid: listMemberSubject => string = "did"

type listCreator
@get external listCreator: listView => listCreator = "creator"
@get external creatorDid: listCreator => string = "did"

type listLabel = {@as("val") value: string}
@get external listLabels: listView => Nullable.t<array<listLabel>> = "labels"
@get external listPurpose: listView => string = "purpose"
@get external listName: listView => string = "name"

type listViewer = {
  blocked: Nullable.t<string>,
  muted: Nullable.t<bool>,
  referenceListOptOut: Nullable.t<string>,
}

@get external listViewer: listView => Nullable.t<listViewer> = "viewer"
@get external listAvatar: listView => Nullable.t<string> = "avatar"
@get external listDescription: listView => Nullable.t<string> = "description"

type creatorViewer = {blocking: Nullable.t<string>, blockedBy: Nullable.t<bool>}
@get external creatorViewer: listCreator => Nullable.t<creatorViewer> = "viewer"
@get external creatorHandle: listCreator => string = "handle"

@get external listCid: listView => string = "cid"

@get external listItemCount: listView => Nullable.t<float> = "listItemCount"

@get external subjectOptedOut: listItemView => Nullable.t<bool> = "subjectOptedOut"

// An undefined-only count is used by callers that deliberately distinguish null.
@get external listItemCountOptional: listView => option<float> = "listItemCount"
