let getNextCursor: array<GroupedNotificationTypes.page<'item>> => option<string>

let getNextCursorFrom: (
  array<'page>,
  'page => array<'item>,
  'page => option<string>,
) => option<string>
