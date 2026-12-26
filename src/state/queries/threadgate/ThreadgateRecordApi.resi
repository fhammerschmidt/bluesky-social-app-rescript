type record = ThreadgatePolicy.record
type client = RescriptAtproto.Client.t
type request = {pdsClient: client, postUri: string}
type writeRequest = {pdsClient: client, postUri: string, threadgate: record}
type updateRequest = {pdsClient: client, postUri: string, allow: array<ThreadgateTypes.setting>}
let \"MAX_HIDDEN_REPLIES": float
let getThreadgateRecord: request => promise<Null.t<record>>
let writeThreadgateRecord: writeRequest => promise<unit>
let upsertThreadgate: (request, Null.t<record> => promise<Nullable.t<record>>) => promise<unit>
let updateThreadgateAllow: updateRequest => promise<unit>
let validateThreadgateRecordOrThrow: record => unit

let updateAllowFor: (client, string, array<ThreadgateTypes.setting>) => promise<unit>
let withHiddenReplyRemoved: (record, string) => record
