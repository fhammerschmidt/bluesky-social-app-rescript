/** Save an image with on-demand OS permission and feedback. */
let useSaveImageToMediaLibrary = () => {
  let translate = Lingui.useLingui().translate
  // Do not request permission on mount for every embedded image.
  let (_, requestPermission, getPermission) = MediaLibrary.usePermissions(
    Some({granularPermissions: [#photo], get: false}),
  )
  React.useCallback3(async uri => {
    SaveImageUi.ensureNative()
    let save = NativeControl.createAwaitGuard(
      SaveImageUi.save,
      () => SaveImageUi.showSaved(translate),
      e => SaveImageUi.showFailure(translate, e),
    )
    // Always check the OS instead of stale cached denial.
    let permission = await getPermission()
    if ExpoMediaLibrary.granted(permission) {
      await save(uri)
    } else if ExpoMediaLibrary.canAskAgain(permission) {
      let askAgain = await requestPermission()
      if ExpoMediaLibrary.granted(askAgain) {
        await save(uri)
      } else {
        RescriptUi.Toast.show(
          React.string(
            translate(
              Lingui.msgTag`Images cannot be saved unless permission is granted to access your photo library.`,
            ),
          ),
          {kind: #error},
        )
      }
    } else {
      SaveImageUi.showDenied(translate)
    }
  }, (requestPermission, getPermission, translate))
}
