type props = {
  item: MessageItemUi.messageItem,
  isGroupChat?: bool,
  prevMessage: Null.t<unknown>,
  nextMessage: Null.t<unknown>,
  relatedProfiles: Util.relatedProfiles,
}

let \"MessageItem": React.component<props>
let \"MessageItemMetadata": React.component<MessageItemParts.metadataProps>

let make: React.component<props>
