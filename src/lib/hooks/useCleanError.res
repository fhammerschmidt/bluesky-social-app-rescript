type cleanedError = {raw: option<string>, clean: option<string>}

let useCleanError = () => {
  let {translate} = Lingui.useLingui()
  React.useCallback1(error => {
    if !JsValue.isTruthy(error) {
      {raw: None, clean: None}
    } else {
      let raw = switch error {
      | JsPromise.Error(error) => JsError.message(error)
      | String(message) => message
      | _ => JsObject.stringify(JsValue.toUnknown(error))
      }
      if NetworkError.isNetworkError(JsValue.toUnknown(raw)) {
        {
          raw: Some(raw),
          clean: Some(
            translate(
              Lingui.msgTag`Unable to connect. Please check your internet connection and try again.`,
            ),
          ),
        }
      } else if (
        String.includes(raw, "Upstream Failure") ||
        String.includes(raw, "NotEnoughResources") ||
        String.includes(raw, "pipethrough network error")
      ) {
        {
          raw: Some(raw),
          clean: Some(
            translate(
              Lingui.msgTag`The server appears to be experiencing issues. Please try again in a few moments.`,
            ),
          ),
        }
      } else if (
        String.includes(raw, "Do not have authorization to set preferences") &&
        String.includes(raw, "app.bsky.actor.defs#personalDetailsPref")
      ) {
        {
          raw: Some(raw),
          clean: Some(
            translate(
              Lingui.msgTag`You cannot update your birthdate while using an app password. Please sign in with your main password to update your birthdate.`,
            ),
          ),
        }
      } else if (
        String.includes(raw, "Bad token scope") || String.includes(raw, "Bad token method")
      ) {
        {
          raw: Some(raw),
          clean: Some(
            translate(
              Lingui.msgTag`This feature is not available while using an app password. Please sign in with your main password.`,
            ),
          ),
        }
      } else if String.includes(raw, "Rate Limit Exceeded") {
        {
          raw: Some(raw),
          clean: Some(
            translate(
              Lingui.msgTag`You've reached the maximum number of requests allowed. Please try again later.`,
            ),
          ),
        }
      } else {
        {
          raw: Some(String.startsWith(raw, "Error: ") ? String.slice(raw, ~start=7) : raw),
          clean: None,
        }
      }
    }
  }, [translate])
}

// Clean text wins over raw text, then the original rejection identity.
let rawMessage = (reason, result: cleanedError) =>
  switch result.raw {
  | Some(raw) if JsValue.isTruthy(raw) => JsValue.toUnknown(raw)
  | _ => JsValue.toUnknown(reason)
  }

let cleanMessage = (reason, result: cleanedError) =>
  switch result.clean {
  | Some(clean) if JsValue.isTruthy(clean) => JsValue.toUnknown(clean)
  | _ => rawMessage(reason, result)
  }

// Native error consumers may deliberately read both fields eagerly.
@get external rawText: cleanedError => Nullable.t<string> = "raw"
@get external cleanText: cleanedError => Nullable.t<string> = "clean"
