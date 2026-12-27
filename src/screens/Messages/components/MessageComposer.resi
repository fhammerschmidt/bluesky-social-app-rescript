type embed = MessageInputEmbed.messageEmbedState

type props = {
  textInputId?: string,
  onSendMessage: (string, option<embed>, option<ConvoStateTypes.message>) => unit,
  messageEmbed: option<embed>,
  setEmbed: option<string> => unit,
  children?: React.element,
  loading?: bool,
}

let \"MessageComposer": React.component<props>

let make: React.component<props>
