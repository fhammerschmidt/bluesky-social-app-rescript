type context = [#StartOnboarding | #AfterOnboarding | #Login | #Home]

@module("#/lib/notifications/notifications")
external useRequestNotificationsPermission: unit => context => promise<unit> =
  "useRequestNotificationsPermission"
