module State = ConvoStateTypes

type input = {
  status: State.status,
  convo: option<Util.convoWithDetails>,
  error: option<State.error>,
  isFetchingHistory: bool,
  hasAllHistory: bool,
  methods: State.methods,
  relatedProfiles: Map.t<string, ProfileModeration.view>,
  getItems: unit => array<State.item>,
}

let generate = (
  {
    status,
    convo,
    error,
    isFetchingHistory,
    hasAllHistory,
    methods,
    relatedProfiles,
    getItems,
  }: input,
): State.t => {
  // Lifecycle events may mark a conversation active before setup finishes.
  // Until the data arrives, it must still be represented as initializing.
  let initializing = () => State.InitializingState({
    items: [],
    convo,
    error: None,
    isFetchingHistory,
    hasAllHistory,
    deleteMessage: None,
    sendMessage: None,
    fetchMessageHistory: None,
    markConvoAccepted: None,
    addReaction: None,
    removeReaction: None,
  })
  switch (status, convo) {
  | (Initializing, _) | (Ready | Backgrounded | Suspended | Disabled, None) => initializing()
  | (Ready, Some(convo)) =>
    ReadyState({
      items: getItems(),
      convo,
      relatedProfiles,
      error: None,
      isFetchingHistory,
      hasAllHistory,
      deleteMessage: methods.deleteMessage,
      sendMessage: methods.sendMessage,
      fetchMessageHistory: methods.fetchMessageHistory,
      markConvoAccepted: methods.markConvoAccepted,
      addReaction: methods.addReaction,
      removeReaction: methods.removeReaction,
    })
  | (Backgrounded, Some(convo)) =>
    BackgroundedState({
      items: getItems(),
      convo,
      relatedProfiles,
      error: None,
      isFetchingHistory,
      hasAllHistory,
      deleteMessage: methods.deleteMessage,
      sendMessage: methods.sendMessage,
      fetchMessageHistory: methods.fetchMessageHistory,
      markConvoAccepted: methods.markConvoAccepted,
      addReaction: methods.addReaction,
      removeReaction: methods.removeReaction,
    })
  | (Suspended, Some(convo)) =>
    SuspendedState({
      items: getItems(),
      convo,
      relatedProfiles,
      error: None,
      isFetchingHistory,
      hasAllHistory,
      deleteMessage: methods.deleteMessage,
      sendMessage: methods.sendMessage,
      fetchMessageHistory: methods.fetchMessageHistory,
      markConvoAccepted: methods.markConvoAccepted,
      addReaction: methods.addReaction,
      removeReaction: methods.removeReaction,
    })
  | (Disabled, Some(convo)) =>
    DisabledState({
      items: getItems(),
      convo,
      relatedProfiles,
      error: None,
      isFetchingHistory,
      hasAllHistory,
      deleteMessage: methods.deleteMessage,
      sendMessage: methods.sendMessage,
      fetchMessageHistory: methods.fetchMessageHistory,
      markConvoAccepted: methods.markConvoAccepted,
      addReaction: methods.addReaction,
      removeReaction: methods.removeReaction,
    })
  | (Failed, _) =>
    ErrorState({
      items: [],
      convo: None,
      error: Option.getUnsafe(error),
      isFetchingHistory: false,
      hasAllHistory: false,
      deleteMessage: None,
      sendMessage: None,
      fetchMessageHistory: None,
      markConvoAccepted: None,
      addReaction: None,
      removeReaction: None,
    })
  | (Uninitialized, _) =>
    UninitializedState({
      items: [],
      convo,
      error: None,
      isFetchingHistory: false,
      hasAllHistory,
      deleteMessage: None,
      sendMessage: None,
      fetchMessageHistory: None,
      markConvoAccepted: None,
      addReaction: None,
      removeReaction: None,
    })
  }
}
