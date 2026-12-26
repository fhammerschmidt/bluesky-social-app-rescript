type record = PostgatePolicy.record
type client = RescriptAtproto.Client.t
type request = {pdsClient: client, postUri: string}
type writeRequest = {pdsClient: client, postUri: string, postgate: record}
let getPostgateRecord: request => promise<Nullable.t<record>>
let writePostgateRecord: writeRequest => promise<unit>
let upsertPostgate: (request, Nullable.t<record> => promise<Nullable.t<record>>) => promise<unit>
