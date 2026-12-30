let setSystemUITheme = (mode, theme: AlfSdk.theme) => {
  if AppEnv.isAndroid {
    NativeControl.tryCatchSync(
      () => {
        let color = switch mode {
        | #theme => RescriptUi.backgroundColor(theme.atoms.bg)
        | #lightbox => "black"
        }
        NativeSystemUi.setBackgroundColorAsync(color)->ignore
      },
      reason =>
        Logger.logger.debug(
          "Could not set system UI theme",
          Some(dict{"safeMessage": JsValue.toUnknown(reason)}),
        ),
    )
  }
}
