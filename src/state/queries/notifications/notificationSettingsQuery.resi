type name = [
  | #like
  | #quote
  | #reply
  | #follow
  | #repost
  | #mention
  | #verified
  | #unverified
  | #likeViaRepost
  | #subscribedPost
  | #repostViaRepost
  | #starterpackJoined
  | #chat
  | #chatRequest
]

type preference = dict<unknown>
type settings
type update = dict<preference>
type queryOptions = {enabled?: bool}
type settingsQuery = ReactQuery.queryResultWithError<settings>
type mutation = ReactQuery.variableMutationResult<update, unit>

@get_index external getPreference: (settings, name) => option<preference> = ""
let isChatPreferenceName: name => bool
let useNotificationSettingsQuery: option<queryOptions> => settingsQuery
let useChatNotificationSettingsQuery: option<queryOptions> => settingsQuery
let useNotificationSettingsUpdateMutation: unit => mutation
