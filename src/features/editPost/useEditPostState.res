module PostView = RescriptAtproto.PostView

@tag("status")
type state =
  | @as("unavailable") Unavailable({})
  | @as("accountTooNew") AccountTooNew({daysLeft: float})
  | @as("available") Available({timeRemaining: float})

@module("#/env") external isDev: bool = "IS_DEV"
@get external accountService: BadgeUi.account => option<string> = "service"
@get external createdAt: ProfileModeration.view => option<string> = "createdAt"
type queryInput = {did: option<string>}
type query = {data: Nullable.t<ProfileModeration.view>}
@module("#/state/queries/profile") external useProfileQuery: queryInput => query = "useProfileQuery"

let isLocalDevEnv = service =>
  switch service {
  | Some(service) if isDev && JsValue.isTruthy(service) =>
    try {
      switch service->Url.make->Url.hostname {
      | "localhost" | "127.0.0.1" | "10.0.2.2" => true
      | _ => false
      }
    } catch {
    | _ => false
    }
  | _ => false
  }

let useTimeRemaining = (post, enabled) => {
  let (remaining, setRemaining) = ReactState.useLazyFloatState(() =>
    enabled ? EditPostUtil.getEditTimeRemainingForPost(post, None) : 0.0
  )
  React.useEffect2(() => {
    if enabled {
      setRemaining(EditPostUtil.getEditTimeRemainingForPost(post, None))
      let intervalRef = ref(Nullable.undefined)
      let interval = Timer.setInterval(() => {
        let next = EditPostUtil.getEditTimeRemainingForPost(post, None)
        setRemaining(next)
        if next == 0.0 {
          Timer.clearInterval(Nullable.getUnsafe(intervalRef.contents))
        }
      }, 1000.0)
      intervalRef.contents = Nullable.make(interval)
      Some(() => Timer.clearInterval(interval))
    } else {
      None
    }
  }, (post, enabled))
  enabled ? remaining : 0.0
}

let useEditPostState = post => {
  let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
  let isAuthor =
    Some(PostView.author(post).did) === currentAccount->Option.map(account => account.BadgeUi.did)
  let isDevEnv = isLocalDevEnv(currentAccount->Option.flatMap(accountService))
  let isEditUnconfirmed = UnconfirmedEdits.useIsEditUnconfirmed(PostView.uri(post))
  let isEditable = isAuthor && !JsValue.isTruthy(PostView.editedAt(post)) && !isEditUnconfirmed
  let {data: profile} = useProfileQuery({
    did: isEditable ? currentAccount->Option.map(account => account.BadgeUi.did) : None,
  })
  let timeRemaining = useTimeRemaining(post, isEditable)
  if !isEditable || timeRemaining == 0.0 {
    Unavailable({})
  } else {
    let accountCreatedAt = switch profile {
    | Nullable.Value(profile) => createdAt(profile)
    | _ => None
    }
    switch EditPostUtil.getAccountEditEligibility(accountCreatedAt, None) {
    | EditPostUtil.TooNew({daysLeft}) if !isDevEnv => AccountTooNew({daysLeft: daysLeft})
    | _ => Available({timeRemaining: timeRemaining})
    }
  }
}
