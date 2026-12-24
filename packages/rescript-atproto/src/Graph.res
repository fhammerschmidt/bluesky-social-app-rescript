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
