type checkLog = {today: Date.t, snoozedAt: option<string>}
type snoozeLog = {snoozedAt: string}

let shouldRequestEmailConfirmation = account =>
  switch account {
  | Nullable.Value(account: SessionAccount.t)
    if !(account.emailConfirmed->Option.getOr(false)) && !ShellOnboarding.isOnboardingActive() =>
    let snoozedAt = PersistedStore.get(PersistedSchema.Key.reminders).lastEmailConfirm
    let today = Date.make()
    Logger.logger.debug(
      "Checking email confirmation reminder",
      Some(({today, snoozedAt}: checkLog)),
    )
    switch snoozedAt {
    | Some(snoozedAt) if JsValue.isTruthy(snoozedAt) =>
      !Time.simpleAreDatesEqual(Date.fromTime(JsDate.parse(snoozedAt)), Date.make())
    | _ => true
    }
  | _ => false
  }

let snoozeEmailConfirmationPrompt = () => {
  let lastEmailConfirm = Date.make()->Date.toISOString
  Logger.logger.debug(
    "Snoozing email confirmation reminder",
    Some(({snoozedAt: lastEmailConfirm}: snoozeLog)),
  )
  let _ = PersistedStore.write(
    PersistedSchema.Key.reminders,
    JsObject.copyWithOverrides(
      PersistedStore.get(PersistedSchema.Key.reminders),
      ({lastEmailConfirm: Some(lastEmailConfirm)}: PersistedSchema.reminders),
    ),
  )
}
