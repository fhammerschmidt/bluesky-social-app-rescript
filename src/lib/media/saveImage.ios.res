/** iOS only needs add-only access to save images. The original macro-based
 * hook returns a fresh handler on every render. */
let useSaveImageToMediaLibrary =
  @directive("'use no memo'") () => {
    let translate = Bindings.Lingui.useLingui().translate
    Bindings.NativeControl.createAwaitChainGuard(
      _ => SaveImageUi.ensureNative(),
      _ => SaveImageUi.requestWriteOnly(true),
      (uri, permission) => {
        if !Bindings.ExpoMediaLibrary.granted(permission) {
          SaveImageUi.showDenied(translate)
          None
        } else {
          Some({Bindings.NativeControl.pending: SaveImageUi.save(uri)})
        }
      },
      () => SaveImageUi.showSaved(translate),
      e => SaveImageUi.showFailure(translate, e),
    )
  }
