type options = {viewerDid?: string}

let hydratePage: (
  RescriptAtproto.Notification.response,
  options,
) => GroupedNotificationTypes.hydratedPage

let getNewestAt: array<RescriptAtproto.Notification.group> => option<float>
