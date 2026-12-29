let context: React.Context.t<DialogTypes.context> = React.createContext({
  DialogTypes.close: _ => (),
  isNativeDialog: false,
  availableWidth: None,
  presentationBottomOffset: 0.0,
  isNativePopover: false,
  nativeSnapPoint: DialogTypes.hiddenSnapPoint,
  disableDrag: false,
  preventDismiss: false,
  setDisableDrag: _ => (),
  isWithinDialog: false,
  isHeightConstrained: false,
  setContentScrollViewTag: _ => (),
})

ReactState.setContextDisplayName(context, "DialogContext")
let \"Context" = context
let useDialogContext = () => React.useContext(context)

let warnUnattached = action =>
  if AppEnv.isDev {
    JsValue.consoleWarn(
      "Attemped to " ++
      action ++ " a dialog control that was not attached to a dialog!\nPlease ensure that the Dialog is mounted when calling open/close",
    )
  }

let useDialogControl = (): DialogTypes.control => {
  let id = React.useId()
  let control = React.useRef(Nullable.make({DialogTypes.open_: _ => (), close: _ => ()}))
  let {?activeDialogs} = DialogStateContext.useDialogStateContext()
  React.useEffect2(() => {
    let activeDialogs = activeDialogs->Option.getOrThrow
    activeDialogs.current->Map.set(id, control)
    Some(() => {activeDialogs.current->Map.delete(id)->ignore})
  }, (id, activeDialogs))
  React.useMemo2((): DialogTypes.control => {
    id,
    ref: control,
    open_: options =>
      switch control.current {
      | Nullable.Value(current) => current.open_(options)
      | _ => warnUnattached("open")
      },
    close: callback =>
      switch control.current {
      | Nullable.Value(current) => current.close(callback)
      | _ => warnUnattached("close")
      },
  }, (id, control))
}
