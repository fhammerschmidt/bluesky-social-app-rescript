@tag("status")
type state =
  | @as("unavailable") Unavailable({})
  | @as("accountTooNew") AccountTooNew({daysLeft: float})
  | @as("available") Available({timeRemaining: float})

let useEditPostState: RescriptAtproto.PostView.t => state
