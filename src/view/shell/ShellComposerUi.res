type options = ShellComposerState.options
type ref = React.ref<Null.t<ComposerLifecycle.cancelRef>>

@module("#/view/com/composer/Composer")
external useComposerCancelRef: unit => ref = "useComposerCancelRef"

let cancel = (ref: ref) =>
  switch ref.current {
  | Null.Value(cancel) => cancel.onPressCancel()
  | Null => ()
  }

@get external themeName: RescriptUi.theme => [#light | #dark | #dim] = "name"

module ComposePost = {
  type props = {
    replyTo: option<ShellComposerState.postRef>,
    onPost: option<option<string> => unit>,
    onPostSuccess: option<option<ComposerCompletion.successData> => unit>,
    quote: option<RescriptAtproto.PostView.t>,
    quoteUri: option<string>,
    mention: option<string>,
    text: option<string>,
    topic: option<ComposerDraftTypes.topic>,
    imageUris: option<array<ShellComposerState.imageUri>>,
    videoUri?: ShellComposerState.videoUri,
    openGallery?: bool,
    cancelRef?: ref,
  }

  @module("#/view/com/composer/Composer") external make: React.component<props> = "ComposePost"
}
