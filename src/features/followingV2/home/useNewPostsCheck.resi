type trigger = V2PostFeedPrepend.checkTrigger

type props<'a> = {
  topFetchedAt: option<float>,
  isEmpty: bool,
  isActive: bool,
  isBusy: bool,
  interval?: float,
  check: trigger => promise<Nullable.t<'a>>,
  onFound: ('a, trigger) => unit,
}

let \"FOCUS_CHECK_AFTER": float
let \"RETURN_STALE_AFTER": float
let useNewPostsCheck: props<'a> => unit
