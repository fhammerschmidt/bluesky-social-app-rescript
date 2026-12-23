let displayName: Bindings.ProfileModeration.view => string
type metadataProps = {item: MessageItemUi.messageItem, style: Bindings.NativeStyle.t}
let \"MessageItemMetadata": React.component<metadataProps>
type blockedProps = {profile: Bindings.ProfileModeration.view, style?: Bindings.NativeStyle.t}
let \"BlockedPlaceholder": React.component<blockedProps>

type captionProps = {
  replyTo: MessageItemUi.reply,
  isFromSelf: bool,
  isGroupChat: bool,
  replierDisplayName: Null.t<string>,
  relatedProfiles: Util.relatedProfiles,
  onPress: option<unit => unit>,
}

let \"ReplyCaption": React.component<captionProps>

type quoteProps = {
  replyTo: MessageItemUi.reply,
  isFromSelf: bool,
  relatedProfiles: Util.relatedProfiles,
  onPress: option<unit => unit>,
}

let \"ReplyQuote": React.component<quoteProps>
