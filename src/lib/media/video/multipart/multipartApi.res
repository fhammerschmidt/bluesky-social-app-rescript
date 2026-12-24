module Types = MultipartApiTypes
module Value = Bindings.JsValue
let \"MultipartUploadError" = Types.multipartErrorClass

let aborted = signal =>
  switch signal {
  | Nullable.Value(signal) => Bindings.Abort.aborted(signal)
  | _ => false
  }

let request = Types.createRequest((options: Types.requestOptions) => {
  let route = options.route
  let token = options.token
  let signal = options.signal
  let method = options.method->Option.getOr(#POST)
  let body = options.body
  let params = options.params
  if aborted(signal) {
    JsExn.throw(Types.abortError())
  }
  {
    fetch: () => {
      let url = VideoUtil.createVideoEndpointUrl(
        route,
        switch params {
        | Some(params) => Nullable.make(params)
        | _ => Nullable.undefined
        },
      )
      let headers = switch body {
      | Some(body) if Value.isTruthy(body) =>
        dict{"Authorization": `Bearer ${token}`, "Content-Type": "application/json"}
      | _ => dict{"Authorization": `Bearer ${token}`}
      }
      Bindings.Fetch.fetchJsonRequest(
        url,
        {
          method,
          headers,
          body: switch body {
          | Some(body) if Value.isTruthy(body) =>
            Some(Bindings.JsObject.stringify(Value.toUnknown(body)))
          | _ => None
          },
          signal,
        },
      )
    },
    onFetchError: error => {
      if aborted(signal) {
        JsExn.throw(Types.abortError())
      }
      Bindings.NativeControl.raiseReason(error)
    },
    finish: (response, text) => {
      let data = if Value.isTruthy(text) {
        try Nullable.make(Bindings.JsObject.parseUnknown(text)) catch {
        | _ => Nullable.undefined
        }
      } else {
        Nullable.undefined
      }
      if !Bindings.Fetch.ok(response) {
        let errorCode = () =>
          switch data {
          | Nullable.Value(data) => Types.code(data)
          | _ => Nullable.undefined
          }
        let message = switch data {
        | Nullable.Value(data) => Types.message(data)
        | _ => Nullable.undefined
        }
        let message = switch message {
        | Nullable.Value(message) if Value.isTruthy(message) => message
        | _ =>
          switch errorCode() {
          | Nullable.Value(code) if Value.isTruthy(code) => code
          | _ => `Video service returned ${Value.toString(Bindings.Fetch.status(response))}`
          }
        }
        JsExn.throw(Types.multipartError(message, errorCode(), Bindings.Fetch.status(response)))
      }
      data
    },
  }
})

let startUpload = (options: Types.start) => {
  let token = options.token
  let video = options.video
  let name = options.name
  let signal = options.signal
  request({
    route: "/xrpc/app.bsky.video.startUpload",
    token,
    signal: Nullable.make(signal),
    method: None,
    body: Some(
      dict{
        "sizeBytes": Value.toUnknown(video.size),
        "mimeType": Value.toUnknown(video.mimeType),
        "name": Value.toUnknown(name),
      },
    ),
    params: None,
  })
}

let finishUpload = (jobId, token, signal) =>
  request({
    route: "/xrpc/app.bsky.video.finishUpload",
    token,
    signal: Nullable.make(signal),
    method: None,
    body: Some(dict{"jobId": Value.toUnknown(jobId)}),
    params: None,
  })

let getUploadStatus = (jobId, token, signal) =>
  request({
    route: "/xrpc/app.bsky.video.getUploadStatus",
    token,
    signal,
    method: Some(#GET),
    body: None,
    params: Some(dict{"jobId": jobId}),
  })

let abortUpload = (jobId, token, signal) =>
  request({
    route: "/xrpc/app.bsky.video.abortUpload",
    token,
    signal,
    method: None,
    body: Some(dict{"jobId": Value.toUnknown(jobId)}),
    params: None,
  })

let completedStatus = (status: Types.status): option<Types.completed> =>
  Types.state(status) == "completed" &&
  Value.isTruthy(Types.completedJobIdNullable(status)) &&
  Value.isTruthy(Types.jobStatusNullable(status))
    ? Some({completedJobId: Types.completedJobId(status), jobStatus: Types.jobStatus(status)})
    : None
