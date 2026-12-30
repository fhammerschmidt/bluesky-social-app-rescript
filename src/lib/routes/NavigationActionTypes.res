type mode = [#navigate | #replace]

type messagesParams = {
  pushToConversation?: string,
  pushToNewGroupChat?: bool,
  animation?: [#push | #pop],
}
