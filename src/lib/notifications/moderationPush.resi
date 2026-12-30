@unboxed type version = | @as("1") V1

type common = {
  reason: [#"moderation-inbox"],
  version: version,
  recipientDid: string,
  serviceDid: string,
}

@tag("section")
type payload =
  | @as("reports") Reports({...common, reportId: string})
  | @as("subjects") Subjects({...common, subject: string})
  | @as("accountStatus") AccountStatus({...common})

let parseModerationPush: unknown => Null.t<payload>
let recipientDid: payload => string
let moderationPushDestination: payload => CommonRoute.t
