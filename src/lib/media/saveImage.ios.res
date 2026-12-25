/** iOS only needs add-only access to save images. The original macro-based
 * hook returns a fresh handler on every render. */
let useSaveImageToMediaLibrary =
  @directive("'use no memo'") () => {
    let translate = Lingui.useLingui().translate
    NativeControl.createAwaitChainGuard(
      _ => SaveImageUi.ensureNative(),
      _ => SaveImageUi.requestWriteOnly(true),
      (uri, permission) => {
        if !ExpoMediaLibrary.granted(permission) {
          SaveImageUi.showDenied(translate)
          None
        } else {
          Some({NativeControl.pending: SaveImageUi.save(uri)})
        }
      },
      () => SaveImageUi.showSaved(translate),
      e => SaveImageUi.showFailure(translate, e),
    )
  }
