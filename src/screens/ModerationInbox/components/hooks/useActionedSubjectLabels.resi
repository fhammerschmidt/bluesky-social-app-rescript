type item = {
  src: string,
  subject: InboxModerationTypes.subject,
  enforcement: InboxModerationTypes.enforcement,
  latestAction?: InboxModerationTypes.action,
}

type labels = {subject: string, summary: option<string>}
let useActionedSubjectLabels: item => option<labels>
