@tag("type")
type groupItem =
  | @as("system-message-group")
  SystemMessageGroup({key: string, items: array<ConvoStateTypes.systemItem>})

@tag("type")
type item =
  | ...ConvoStateTypes.item
  | ...groupItem
  | @as("system-message-date-divider") SystemMessageDateDivider({key: string, sentAt: string})

let key: item => string
let groupSystemMessages: array<ConvoStateTypes.item> => array<item>
