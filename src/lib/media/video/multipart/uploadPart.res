module Types = MultipartWorkerTypes
module Api = MultipartApiTypes
module Xhr = Bindings.Xhr
module Abort = Bindings.Abort
module Value = Bindings.JsValue

let sendPart = (jobId, token, args: Types.partArgs) => {
  let part = args.part
  let chunk = args.chunk
  let onProgress = args.onProgress
  let signal = args.signal
  Promise.make((resolve, reject) => {
    if Abort.aborted(signal) {
      reject(Api.abortError() :> JsError.t)
    } else {
      let xhr = Xhr.make()
      Xhr.setTimeout(xhr, Int.toFloat(Constants.\"MULTIPART_PART_TIMEOUT_MS"))
      let abort = () => Xhr.abort(xhr)
      Abort.addEventListener(signal, "abort", abort, {once: true})
      let settled = ref(false)
      let cleanup = () => {
        Abort.removeEventListener(signal, "abort", abort)
        Xhr.onReadyStateChange(xhr, Nullable.null)
      }
      let rejectOnce = (error: JsError.t) => {
        if !settled.contents {
          settled := true
          cleanup()
          reject(error)
        }
      }
      let resolveOnce = result => {
        if !settled.contents {
          settled := true
          cleanup()
          resolve(result)
        }
      }
      Xhr.addProgressListener(Xhr.upload(xhr), #progress, event => onProgress(event.loaded))
      Xhr.onError(xhr, () => rejectOnce(Bindings.NativeControl.typeError("Network request failed")))
      Xhr.onTimeout(xhr, () =>
        rejectOnce(Bindings.NativeControl.typeError("Multipart part upload timed out"))
      )
      Xhr.onAbort(xhr, () => rejectOnce(Api.abortError() :> JsError.t))
      Xhr.onLoad(xhr, () => {
        let data = try Bindings.JsObject.parseUnknown(Xhr.responseText(xhr)) catch {
        | _ => Value.toUnknown(dict{})
        }
        if Xhr.status(xhr) < 200. || Xhr.status(xhr) >= 300. {
          let message = switch Types.message(data) {
          | Nullable.Value(message) if Value.isTruthy(message) => message
          | _ =>
            switch Types.code(data) {
            | Nullable.Value(code) if Value.isTruthy(code) => code
            | _ => `Video service returned ${Value.toString(Xhr.status(xhr))}`
            }
          }
          rejectOnce(Api.multipartError(message, Types.code(data), Xhr.status(xhr)) :> JsError.t)
        } else {
          onProgress(part.size)
          resolveOnce({
            Types.partNumber: switch Types.partNumber(data) {
            | Nullable.Value(n) => n
            | _ => part.partNumber
            },
            sizeBytes: switch Types.sizeBytes(data) {
            | Nullable.Value(n) => n
            | _ => part.size
            },
          })
        }
      })
      Xhr.onReadyStateChange(
        xhr,
        Nullable.make(() => {
          if Xhr.readyState(xhr) == Xhr.headersReceived && Xhr.status(xhr) >= 400. {
            // React Native may otherwise stall waiting for the error body.
            let status = Xhr.status(xhr)
            rejectOnce(
              Api.multipartError(
                `Video service returned ${Value.toString(status)}`,
                Nullable.undefined,
                status,
              ) :> JsError.t,
            )
            Xhr.abort(xhr)
          }
        }),
      )
      Xhr.openRequest(
        xhr,
        #POST,
        VideoUtil.createVideoEndpointUrl(
          "/xrpc/app.bsky.video.uploadPart",
          Nullable.make(dict{"jobId": jobId, "partNumber": Value.toString(part.partNumber)}),
        ),
      )
      Xhr.setRequestHeader(xhr, "Content-Type", "application/octet-stream")
      Xhr.setRequestHeader(xhr, "Authorization", `Bearer ${token}`)
      Xhr.sendBytes(xhr, chunk)
    }
  })
}

let createUploadPart = (jobId, getToken) =>
  Types.createUploadAttempt(
    jobId,
    getToken,
    sendPart,
    error =>
      switch error {
      | MultipartUtils.MultipartError(error) =>
        Api.errorStatus(error) === Some(401.) || Api.errorCode(error) === Some("AuthRequired")
      | _ => false
      },
    args => args.onProgress(0.),
  )
