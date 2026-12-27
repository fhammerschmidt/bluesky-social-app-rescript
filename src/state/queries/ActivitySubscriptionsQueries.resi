type declaration = {
  @as("$type") tag: [#"app.bsky.notification.declaration"],
  allowSubscriptions: string,
}

let \"RQKEY_getActivitySubscriptions": array<string>
let \"RQKEY_getNotificationDeclaration": array<string>

let useActivitySubscriptionsQuery: unit => ReactQuery.infiniteQueryResult<
  ProfileRelationCache.subscriptionsPage,
>

let useNotificationDeclarationQuery: unit => ReactQuery.queryWithStatus<
  RescriptAtproto.Client.readResult<declaration>,
>

let useNotificationDeclarationMutation: unit => ReactQuery.variableMutationResult<
  declaration,
  RescriptAtproto.Client.writeRef,
>

let findAllProfilesInQueryData: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
