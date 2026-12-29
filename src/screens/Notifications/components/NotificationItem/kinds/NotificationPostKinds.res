module Style = NativeStyle

type mode = Reply | Quote | Mention

let kind = mode =>
  switch mode {
  | Reply => "reply"
  | Quote => "quote"
  | Mention => "mention"
  }

let icon = mode =>
  switch mode {
  | Reply => SvgIconNotification.\"NotificationReplySmall_Filled_Corner0_Rounded"
  | Quote => SvgIconNotification.\"NotificationQuoteSmall_Filled_Corner0_Rounded"
  | Mention => SvgIconNotification.\"NotificationMentionSmall_Filled_Corner0_Rounded"
  }

module PostRow = {
  @react.component
  let make = (
    ~mode,
    ~post,
    ~parent: option<GroupedNotificationTypes.parentPost>,
    ~isRead,
    ~id,
    ~indexedAt,
  ) => {
    switch PostShadow.usePostShadow(post) {
    | Tombstone(_) => React.null
    | Post(_) =>
      let profile = PostModeration.author(post)
      <Root
        href={NotificationLinks.makePostLink(post)}
        isRead
        accessible=false
        testID={"notification-" ++ kind(mode) ++ "-" ++ id}
      >
        <Avatar profile icon={icon(mode)} tone=#conversation />
        <Root.ContentView style={Style.Array([RescriptUi.gapSm])}>
          <NativeView
            style={Style.Array([
              RescriptUi.gapXs,
              RescriptUi.web(Style.Object(dict{"zIndex": JsValue.toUnknown(1)})),
            ])}
          >
            <NotificationPost.AuthorView profile />
            {switch parent {
            | None => ReactElements.falseNode
            | Some(parent) =>
              <NotificationPost.ReplyContextView
                parent variant={mode === Reply ? #reply : #inReply}
              />
            }}
            <NotificationPost.PostBodyView post />
            <NotificationText.TimestampText date=indexedAt />
          </NativeView>
          <NotificationPost.PostActionsView post />
        </Root.ContentView>
      </Root>
    }
  }
}
