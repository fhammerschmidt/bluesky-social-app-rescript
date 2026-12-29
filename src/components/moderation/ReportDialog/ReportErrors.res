type kind = [#"account-takedown" | #"invalid-reason-type" | #"service-unavailable" | #unexpected]

type tags = {
  report_error_kind: kind,
  report_error_bucket: string,
  report_xrpc_error?: string,
  report_http_status?: int,
}

type classification = {kind: kind, shouldReport: bool, fingerprint: array<string>, tags: tags}

@module("#/lib/strings/errors")
external isRetryableHttpStatus: int => bool = "isRetryableHttpStatus"

@module("#/lib/strings/errors")
external shouldRetryError: RescriptAtproto.XrpcError.responseError => bool = "shouldRetryError"

let classification = (kind, bucket, shouldReport, ~code=?, ~status=?, ()): classification => {
  kind,
  shouldReport,
  fingerprint: ["{{ default }}", `report-dialog:${bucket}`],
  tags: switch (code, status) {
  | (Some(code), Some(status)) => {
      report_error_kind: kind,
      report_error_bucket: bucket,
      report_xrpc_error: code,
      report_http_status: status,
    }
  | _ => {report_error_kind: kind, report_error_bucket: bucket}
  },
}

let classifyReportError = raw =>
  switch RescriptAtproto.XrpcError.fromRaw(raw) {
  | Response(error) =>
    let code = RescriptAtproto.XrpcError.code(error)
    let status = RescriptAtproto.XrpcError.status(error)
    let message = RescriptAtproto.XrpcError.message(error)
    let (kind, bucket, shouldReport) = if code === "AccountTakedown" {
      (#"account-takedown", "account-takedown", false)
    } else if message->String.startsWith("Invalid reason type") {
      (#"invalid-reason-type", "invalid-reason-type", true)
    } else {
      switch message {
      | "Failed to perform upstream request" => (#"service-unavailable", "upstream-fetch", true)
      | "Internal Server Error" => (#"service-unavailable", "upstream-internal", true)
      | _ =>
        switch message->String.match(/^Upstream server responded with a (\d{3}) error$/) {
        | Some(match) =>
          let upstreamStatus = match->Array.getUnsafe(1)->Option.getOr("")
          let kind = if upstreamStatus->Int.fromString->Option.mapOr(false, isRetryableHttpStatus) {
            #"service-unavailable"
          } else {
            #unexpected
          }
          (kind, `upstream-http-${upstreamStatus}`, true)
        | None if shouldRetryError(error) => (
            #"service-unavailable",
            `xrpc-retryable-${Int.toString(status)}`,
            true,
          )
        | None => (#unexpected, `xrpc-other-${Int.toString(status)}`, true)
        }
      }
    }
    classification(kind, bucket, shouldReport, ~code, ~status, ())
  | _ => classification(#unexpected, "unexpected", true, ())
  }
