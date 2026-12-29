type options<'state> = {
  initialState: 'state,
  runMutation: ('state, bool) => promise<'state>,
  onSuccess: 'state => unit,
}

type task<'state> = {isOn: bool, resolve: 'state => unit, reject: JsPromise.reason => unit}

type queue<'state> = {
  mutable activeTask: option<task<'state>>,
  mutable queuedTask: option<task<'state>>,
}

let abortError = () => {
  let error = JsPromise.emptyError()
  JsPromise.setErrorName(error, "AbortError")
  JsPromise.Error(error)
}

let useToggleMutationQueue = ({initialState, runMutation, onSuccess}: options<'state>) => {
  // Mutable queue: these transitions deliberately don't trigger rendering.
  let queue = React.useRef({activeTask: None, queuedTask: None}).current
  let processQueue = async () => {
    if Option.isNone(queue.activeTask) {
      // Capture the rendered state only when starting the queue.
      let confirmedState = ref(initialState)
      let finish = () => {
        onSuccess(confirmedState.contents)
        queue.activeTask = None
        queue.queuedTask = None
      }
      let rec drain = () => {
        let waiting = ref(None)
        while true {
          switch queue.queuedTask {
          | None => break
          | Some(nextTask) =>
            let prevTask = queue.activeTask
            queue.activeTask = Some(nextTask)
            queue.queuedTask = None
            switch prevTask {
            | Some(prevTask) if prevTask.isOn === nextTask.isOn =>
              // Preserve the original skip of repeated updates.
              prevTask.reject(abortError())
            | _ =>
              // A synchronous throw is caught immediately, before any await.
              switch NativeControl.tryCatchSync(
                () => Some(runMutation(confirmedState.contents, nextTask.isOn)),
                reason => {
                  nextTask.reject(reason)
                  None
                },
              ) {
              | None => ()
              | Some(promise) =>
                waiting.contents = Some((nextTask, promise))
                break
              }
            }
          }
        }
        switch waiting.contents {
        | None => finish()
        | Some((nextTask, promise)) =>
          // Continue in the native await's finally, not a second await:
          // the next mutation starts in the same promise turn as the old loop.
          NativeControl.createAwaitFinallyGuardWithSuccess(
            () => (),
            () => promise,
            reason => nextTask.reject(reason),
            () => drain(),
            state => {
              confirmedState.contents = state
              nextTask.resolve(state)
            },
          )()->ignore
        }
      }
      drain()
    }
  }
  let queueToggle = isOn =>
    JsPromise.makeRaw((resolve, reject) => {
      queue.queuedTask->Option.forEach(task => task.reject(abortError()))
      queue.queuedTask = Some({isOn, resolve, reject})
      processQueue()->ignore
    })
  let queueToggleRef = React.useRef(queueToggle)
  React.useEffectOnEveryRender(() => {
    queueToggleRef.current = queueToggle
    None
  })
  React.useCallback0(isOn => queueToggleRef.current(isOn))
}
