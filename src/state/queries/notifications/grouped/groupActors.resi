type notificationGroup = {...GroupedNotificationTypes.actorGroup, count: float}
type groupActorsPage = {dids: array<string>, profiles: array<GroupedNotificationTypes.profile>}
let getNotificationGroup: GroupedNotificationTypes.groupNotification => notificationGroup
let \"GROUP_ACTORS_PAGE_SIZE": float
let getUnresolvedActorDids: GroupedNotificationTypes.actorGroup => array<string>
let getNextActorDids: (array<string>, array<groupActorsPage>) => array<string>

let createGroupActorsPage: (
  array<string>,
  array<GroupedNotificationTypes.profile>,
) => groupActorsPage

let selectLoadedActors: (
  array<groupActorsPage>,
  array<string>,
  option<ProfileModeration.options>,
) => array<GroupedNotificationTypes.profile>
