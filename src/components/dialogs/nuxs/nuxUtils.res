let createIsEnabledCheck = cb => cb
let oneDay = 86400000.

// A missing account creation timestamp fails closed, as in the original policy.
let isDaysOld = (days, createdAt) =>
  switch createdAt {
  | Nullable.Value(createdAt) if createdAt != "" =>
    let now = Date.now()
    let then_ = Date.fromString(createdAt)->Date.getTime
    then_ +. oneDay *. days < now
  | _ => false
  }

let isExistingUserAsOf = (date, createdAt) =>
  switch createdAt {
  | Nullable.Value(createdAt) if createdAt != "" =>
    let threshold = Bindings.JsDate.parse(date)
    let then_ = Date.fromString(createdAt)->Date.getTime
    then_ < threshold
  | _ => false
  }
