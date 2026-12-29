module Ui = RescriptUi
module Style = NativeStyle

@react.component
let make = () => {
  let state = ShellComposerState.useComposerState()
  let theme = Ui.useTheme()
  let open_ = Option.isSome(state)
  let name = ShellComposerUi.themeName(theme)
  React.useEffect2(() =>
    if open_ {
      let entry = NativeStatusBar.pushStackEntry({
        barStyle: name === #light ? #"dark-content" : #"light-content",
        animated: true,
      })
      Some(() => NativeStatusBar.popStackEntry(entry))
    } else {
      None
    }
  , (open_, name))
  switch state {
  | None => React.null
  | Some(state) =>
    <Reanimated.ModalSlideView
      style={Style.Array([Ui.absolute, Ui.inset0, Style.Object(theme.atoms.bg)])}
      entering={Reanimated.slideInDown
      ->Reanimated.duration(300.)
      ->Reanimated.easeBuilder(Reanimated.out(Reanimated.exp))}
      exiting={Reanimated.slideOutDown
      ->Reanimated.duration(200.)
      ->Reanimated.easeBuilder(Reanimated.inward(Reanimated.quad))}
      ariaModal=true
      accessibilityViewIsModal=true
    >
      {switch state.editPost {
      | Some(post) => <EditPostComposer post cancelRef=None />
      | None =>
        <ShellComposerUi.ComposePost
          replyTo=state.replyTo
          onPost=state.onPost
          onPostSuccess=state.onPostSuccess
          quote=state.quote
          quoteUri=state.quoteUri
          mention=state.mention
          text=state.text
          topic=state.topic
          imageUris=state.imageUris
          videoUri=?state.videoUri
          openGallery=?state.openGallery
        />
      }}
    </Reanimated.ModalSlideView>
  }
}

let \"Composer" = make
