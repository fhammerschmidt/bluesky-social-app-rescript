type props = {children: React.element}

// Transitional typed boundary to the existing email-verification composer hook.
@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => ShellComposerState.openControls = "useOpenComposer"

let useHotkeysContext = ReactHotkeys.useHotkeysContext

let useKeyboardShortcuts = () => {
  let {openComposer} = useOpenComposer()
  let {hasSession} = SessionContexts.useSession()
  let {translate} = Lingui.useLingui()
  ReactHotkeys.useHotkeysWithDeps(
    "n",
    () => {
      if hasSession {
        openComposer({logContext: #Other})->ignore
      }
    },
    {scopes: ["global"], description: translate(Lingui.msgTag`Compose new post`)},
    [openComposer],
  )->ignore
  ReactHotkeys.useHotkeys(
    "slash",
    Events.emitFocusSearch,
    {
      scopes: ["global"],
      preventDefault: true,
      description: translate(Lingui.msgTag`Focus the search field`),
      // Support international and alternate keyboard layouts.
      useKey: true,
    },
  )->ignore
}

module KeyboardShortcuts = {
  @react.componentWithProps
  let make = ({children}: props) => {
    useKeyboardShortcuts()
    children
  }
}

@react.componentWithProps
let make = ({children}: props) =>
  <ReactHotkeys.Provider initiallyActiveScopes={["global"]}>
    <KeyboardShortcuts>{children}</KeyboardShortcuts>
  </ReactHotkeys.Provider>

let \"Provider" = make
