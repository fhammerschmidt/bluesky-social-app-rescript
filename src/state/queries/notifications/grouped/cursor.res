let maxEmptyPages = 5.0
@get external notifications: GroupedNotificationTypes.page<'item> => array<'item> = "notifications"
@get external cursor: GroupedNotificationTypes.page<'item> => option<string> = "cursor"

// Stop after a run of empty hydrated pages, even if the server still has a cursor.
let getNextCursorFrom = (pages, notifications, cursor) => {
  let emptyPages = ref(0.0)
  let index = ref(JsArray.rawLength(pages) - 1.0)
  while index.contents >= 0.0 {
    if JsArray.rawLength(notifications(JsArray.getAtNumber(pages, index.contents))) > 0.0 {
      break
    }
    emptyPages.contents = emptyPages.contents + 1.0
    index.contents = index.contents - 1.0
  }
  if emptyPages.contents >= maxEmptyPages {
    None
  } else {
    switch JsArray.atNullable(pages, -1.0) {
    | Nullable.Value(page) => cursor(page)
    | _ => None
    }
  }
}

let getNextCursor = pages => getNextCursorFrom(pages, notifications, cursor)
