let useOpenComposer = () => {
  let {openComposer} = ShellComposerState.useOpenComposer()
  let requireEmailVerification = UseRequireEmailVerification.useRequireEmailVerification()
  React.useMemo2((): ShellComposerState.openControls => {
    openComposer: requireEmailVerification(
      openComposer,
      ~config={
        instructions: [
          React.jsxKeyed(
            Lingui.transComponent,
            Lingui.msgTag`Before creating a post or replying, you must first verify your email.`,
            ~key="pre-compose",
            (),
          ),
        ],
      },
    ),
  }, (openComposer, requireEmailVerification))
}
