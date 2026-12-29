// Contexts are wire strings. Keep the legacy enum objects for TS callers.
type context = [
  | #logger
  | #session
  | #notifications
  | #"conversation-agent"
  | #"dms-agent"
  | #"report-dialog"
  | #"feed-feedback"
  | #"post-source"
  | #"age-assurance"
  | #"policy-update"
  | #geolocation
  | #drafts
  | #growthbook
  | #metric
]

type level = [#debug | #info | #log | #warn | #error]

let \"LogContext": dict<context> = dict{
  "Default": #logger,
  "Session": #session,
  "Notifications": #notifications,
  "ConversationAgent": #"conversation-agent",
  "DMsAgent": #"dms-agent",
  "ReportDialog": #"report-dialog",
  "FeedFeedback": #"feed-feedback",
  "PostSource": #"post-source",
  "AgeAssurance": #"age-assurance",
  "PolicyUpdate": #"policy-update",
  "Geolocation": #geolocation,
  "Drafts": #drafts,
  "Growthbook": #growthbook,
  "Metric": #metric,
}

let \"LogLevel": dict<level> = dict{
  "Debug": #debug,
  "Info": #info,
  "Log": #log,
  "Warn": #warn,
  "Error": #error,
}

@unboxed type message = Text(string) | Error(JsError.t)
// Logging is a deliberately open metadata boundary. Reserved fields are
// interpreted by the transports; arbitrary application context is retained.
type metadata = dict<unknown>
type transport = (level, option<context>, message, metadata, float) => unit
