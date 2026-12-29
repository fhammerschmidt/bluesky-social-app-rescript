let alert = (title, message, buttons) => {
  let text = [title, message->Option.getOr("")]->Array.filter(JsValue.isTruthy)->Array.join("\n")
  switch buttons {
  | None => BrowserNavigation.alert(text)
  | Some(buttons) if Array.length(buttons) == 0 => BrowserNavigation.alert(text)
  | Some(buttons) =>
    let confirmed = BrowserNavigation.confirm(text)
    let selected =
      buttons->Array.find((button: AlertTypes.button) =>
        confirmed ? button.style !== Some(#cancel) : button.style === Some(#cancel)
      )
    switch selected {
    | Some(button) if button.onPress->Nullable.fromOption->Nullable.toOption->Option.isSome =>
      let _ = AlertTypes.press(button)
    | _ => ()
    }
  }
}

let \"Alert": AlertTypes.t = {alert: alert}
