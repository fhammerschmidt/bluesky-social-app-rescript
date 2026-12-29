let withColor = ((openCode, closeCode)) => {
  let openColor = `\x1b[${Int.toString(openCode)}m`
  let close = `\x1b[${Int.toString(closeCode)}m`
  let regex = RegExp.fromString(`\\x1b\\[${Int.toString(closeCode)}m`, ~flags="g")
  text =>
    openColor ++
    (text->String.includes(close) ? text->String.replaceRegExp(regex, close ++ openColor) : text) ++
    close
}

let consoleTransport: LoggerTypes.transport = (level, context, message, metadata, timestamp) => {
  let hasMetadata = metadata->Dict.keysToArray->Array.length !== 0
  let timestamp = DateFns.formatTimestamp(timestamp, "HH:mm:ss")
  let hasMessage = JsValue.isTruthy(message)
  let messageText = if hasMessage {
    switch message {
    | LoggerTypes.Text(text) => text
    | Error(error) => JsPromise.errorToString(error)
    }
  } else {
    ""
  }
  let contextText =
    context
    ->Option.filter(JsValue.isTruthy)
    ->Option.map(value => (value :> string))
    ->Option.getOr("")
  if AppEnv.isWeb {
    let cssColor = switch level {
    | #debug => "magenta"
    | #info => "dodgerblue"
    | #log => "green"
    | #warn => "orange"
    | #error => "red"
    }
    let contextStr = contextText !== "" ? ` (${contextText})` : ""
    let messageStr = hasMessage ? ` ${messageText}` : ""
    let styledPart = `%c${timestamp}${contextStr}%c${messageStr}`
    let style = `color: ${cssColor}; font-weight: bold`
    if hasMetadata {
      JsValue.consoleGroupCollapsed(styledPart, style, "color: inherit")
      JsValue.consoleLog(LoggerUtil.prepareMetadata(metadata))
      JsValue.consoleGroupEnd()
    } else {
      JsValue.consoleLogStyled(styledPart, style, "color: inherit")
    }
  } else {
    let codes = switch level {
    | #debug => (35, 39)
    | #info => (36, 39)
    | #log => (32, 39)
    | #warn => (33, 39)
    | #error => (31, 39)
    }
    let colorize = withColor(codes)
    let msg = colorize(timestamp)
    let msg = contextText !== "" ? msg ++ " " ++ colorize(`(${contextText})`) : msg
    let msg = hasMessage ? msg ++ " " ++ messageText : msg
    let msg = hasMetadata
      ? msg ++
        " " ++
        JsObject.stringifyPretty(JsValue.toUnknown(LoggerUtil.prepareMetadata(metadata)), 2)
      : msg
    JsValue.consoleLog(msg)
  }
  switch message {
  | LoggerTypes.Error(value) if JsObject.isError(JsValue.toUnknown(value)) =>
    JsValue.consoleErrorValue(value)
  | _ => ()
  }
}
