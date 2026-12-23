type section = [#reports | #subjects | #accountStatus]

type payload = {
  reason: [#"moderation-inbox"],
  version: string,
  recipientDid: string,
  serviceDid: string,
  section: section,
  reportId?: string,
  subject?: string,
}

type params = {
  moderationService?: string,
  id?: string,
  subject?: string,
  tab?: [#account],
  status?: [#"open"],
}

type destination = {
  name: [#ModerationInboxReportDetails | #ModerationInboxNoticeDetails | #ModerationInbox],
  params: params,
}

let parseModerationPush: unknown => Null.t<payload>
let moderationPushDestination: payload => destination
