// Hardware back closes the most recent active surface first.
let useCloseAnyActiveElement = () => {
  let {closeLightbox} = LightboxState.useLightboxControls()
  let {closeComposer} = ShellComposerState.useComposerControls()
  let {?closeAllDialogs} = DialogStateContext.useDialogStateControlContext()
  let closeAllDialogs = closeAllDialogs->Option.getUnsafe
  let setDrawerOpen = DrawerOpen.useSetDrawerOpen()
  React.useCallback4(() => {
    if closeLightbox() {
      true
    } else if closeAllDialogs() {
      true
    } else if closeComposer() {
      true
    } else {
      setDrawerOpen(false)
      false
    }
  }, (closeLightbox, closeComposer, setDrawerOpen, closeAllDialogs))
}

// Navigation clears all active surfaces regardless of their previous state.
let useCloseAllActiveElements = () => {
  let {closeLightbox} = LightboxState.useLightboxControls()
  let {closeComposer} = ShellComposerState.useComposerControls()
  let {?closeAllDialogs} = DialogStateContext.useDialogStateControlContext()
  let closeAllDialogs = closeAllDialogs->Option.getUnsafe
  let setDrawerOpen = DrawerOpen.useSetDrawerOpen()
  React.useCallback4(() => {
    closeLightbox()->ignore
    closeComposer()->ignore
    closeAllDialogs()->ignore
    setDrawerOpen(false)
  }, (closeLightbox, closeComposer, closeAllDialogs, setDrawerOpen))
}
