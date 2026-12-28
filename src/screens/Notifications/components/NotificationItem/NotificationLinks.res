let makePostLink = post =>
  PostUi.makeProfileLink(
    PostModeration.author(post),
    [
      "post",
      RescriptAtproto.AtUri.make(RescriptAtproto.PostView.uri(post))->RescriptAtproto.AtUri.rkey,
    ],
  )

// Keep web navigation paths below the load balancer's size limit.
let maxActivityListPosts = 150

let makeActivityListLink = uris =>
  "/notifications/activity?posts=" ++
  Url.encodeURIComponent(uris->Array.slice(~start=0, ~end=maxActivityListPosts)->Array.join(","))
