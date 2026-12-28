module Ui = RescriptUi
module Style = NativeStyle

module WidthProvider = {
  @module("#/alf") @scope("BreakpointWidthContext")
  external make: React.component<React.Context.props<option<float>>> = "Provider"
}

module TooltipProvider = {
  type props = {children: React.element}
  @module("#/components/Tooltip") external make: React.component<props> = "SheetCompatProvider"
}

module ComposerSafeArea = {
  @react.component
  let make = (~children) =>
    AppEnv.isIpad ? <NativeSafeArea.Provider>{children}</NativeSafeArea.Provider> : children
}

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let state = ShellComposerState.useComposerState()
  let ref = ShellComposerUi.useComposerCancelRef()
  let (width, setWidth) = React.useState(() => None)
  let open_ = Option.isSome(state)
  // The native modal retains its edit screen during the close animation.
  let (editPost, setEditPost) = React.useState(() => state->Option.flatMap(state => state.editPost))
  switch state {
  | Some(state) if state.editPost !== editPost => setEditPost(_ => state.editPost)
  | _ => ()
  }
  React.useEffect1(() =>
    if open_ && !Ui.isLiquidGlass {
      let entry = NativeStatusBar.pushStackEntry({barStyle: #"light-content", animated: true})
      Some(() => NativeStatusBar.popStackEntry(entry))
    } else {
      None
    }
  , [open_])
  <NativeControls.SheetModal
    ariaModal=true
    accessibilityViewIsModal=true
    visible=open_
    presentationStyle={AppEnv.isIpad ? #formSheet : #pageSheet}
    supportedOrientations={AppEnv.isIpad
      ? [#portrait, #"portrait-upside-down", #"landscape-left", #"landscape-right"]
      : [#portrait]}
    animationType=#slide
    onRequestClose={() => ShellComposerUi.cancel(ref)}
    backdropColor="transparent"
  >
    <ComposerSafeArea>
      <NativeView.DetailedStyledLayout
        onLayout={event => setWidth(_ => Some(event.nativeEvent.layout.width))}
        style={Style.Array([Ui.flex1, Style.Object(theme.atoms.bg)])}
      >
        <WidthProvider value=width>
          <TooltipProvider>
            {switch editPost {
            | Some(post) => <EditPostComposer post cancelRef=Some(ref) />
            | None =>
              <ShellComposerUi.ComposePost
                cancelRef=ref
                replyTo={state->Option.flatMap(state => state.replyTo)}
                onPost={state->Option.flatMap(state => state.onPost)}
                onPostSuccess={state->Option.flatMap(state => state.onPostSuccess)}
                quote={state->Option.flatMap(state => state.quote)}
                quoteUri={state->Option.flatMap(state => state.quoteUri)}
                mention={state->Option.flatMap(state => state.mention)}
                text={state->Option.flatMap(state => state.text)}
                topic={state->Option.flatMap(state => state.topic)}
                imageUris={state->Option.flatMap(state => state.imageUris)}
                videoUri=?{state->Option.flatMap(state => state.videoUri)}
              />
            }}
          </TooltipProvider>
        </WidthProvider>
      </NativeView.DetailedStyledLayout>
    </ComposerSafeArea>
  </NativeControls.SheetModal>
}

let \"Composer" = make
