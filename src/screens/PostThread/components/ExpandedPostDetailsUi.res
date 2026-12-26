type post = RescriptAtproto.PostView.t
type datedRecord = {createdAt: string}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<datedRecord> = "post"

@module("#/lib/strings/time")
external niceDateTimestamp: (Lingui.i18n, string, [#"dot separated"]) => string = "niceDate"

@module("#/lib/strings/time")
external niceDateWithStyle: (Lingui.i18n, Date.t, [#medium]) => string = "niceDate"

@module("#/lib/strings/time") external niceDate: (Lingui.i18n, Date.t) => string = "niceDate"

module WhoCanReply = {
  type props = {post: post, isThreadAuthor: bool, plain: bool}
  @module("#/components/WhoCanReply") external make: React.component<props> = "WhoCanReply"
}

module EditedLabel = {
  type props = {post: post}
  @module("#/components/Post/Edited") external make: React.component<props> = "EditedLabel"
}

module ArchiveButton = {
  type props = {
    label: string,
    accessibilityHint: string,
    onPress: NativeEvents.gestureResponderEvent => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module BoldNativeText = {
  type props = {style: NativeStyle.t}
  @module("react-native") external make: React.component<props> = "Text"
}
