let isAppealDecision: InboxModerationTypes.action => bool

let currentAccountAction: (
  InboxModerationTypes.detail,
  array<InboxModerationTypes.action>,
) => option<InboxModerationTypes.action>

let appealAction: (
  InboxModerationTypes.detail,
  array<InboxModerationTypes.action>,
) => option<InboxModerationTypes.action>

type reference = {
  @as("$type")
  kind: [
    | #"tools.ozone.inbox.appealActionedSubject#actionRef"
    | #"tools.ozone.inbox.appealActionedSubject#takedownRef"
  ],
  id?: float,
}

let appealReference: (
  InboxModerationTypes.detail,
  option<InboxModerationTypes.action>,
) => option<reference>
