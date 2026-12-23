type embedProps = {
  embed: ComposerDraftTypes.embed,
  dispatch: ComposerDraftTypes.postAction => unit,
  clearVideo: unit => unit,
  canRemoveQuote: bool,
  isActivePost: bool,
  hasPoll?: bool,
}

type pillsProps = {
  isReply: bool,
  thread: ComposerDraftTypes.thread,
  post: ComposerDraftTypes.post,
  dispatch: ComposerDraftTypes.action => unit,
  bottomBarAnimatedStyle: Bindings.NativeStyle.t,
}

let \"ComposerEmbeds": React.component<embedProps>
let \"ComposerPills": React.component<pillsProps>
