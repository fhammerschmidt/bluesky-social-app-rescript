type report = {title: string, description: string, handle: string}

@module("#/logger/sentry/lib") @scope("Sentry")
external withScope: (SentryScope.t => unit) => unit = "withScope"

let sendErrorReport = ({title, description, handle}: report) => {
  let name = Slugify.make(title, {lower: true, strict: true})->String.slice(~start=0, ~end=32)
  withScope(scope => {
    SentryScope.addAttachment(
      scope,
      {
        filename: name ++ ".json",
        data: JsObject.stringify(JsValue.toUnknown(LogDump.getEntries())),
        contentType: "application/json",
      },
    )
    SentryScope.setExtras(scope, {title, description, handle})
    SentryScope.captureMessage(scope, `[USER REPORT] ${handle} ${name}`, #error)
  })
}
