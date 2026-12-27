type result = [#success | #unknown]
type state = {result: result, actorDid: string}
type rawState = {result?: string, actorDid?: string}

let parseState = (input: option<rawState>): option<state> =>
  switch input {
  | Some({?result, actorDid: ?Some(actorDid)}) if actorDid !== "" =>
    Some({
      result: switch result {
      | Some("success") => #success
      | _ => #unknown
      },
      actorDid,
    })
  | _ => None
  }

type phase = Verifying | Succeeded | ConnectionIssue
type clientInput = {appviewClient: RescriptAtproto.Client.t}

@module("#/ageAssurance")
external refetchState: clientInput => promise<Nullable.t<AgeAssuranceServerDataUi.serverData>> =
  "refetchAgeAssuranceServerState"

@module("#/lib/async/retry")
external retry: (
  float,
  JsPromise.reason => bool,
  unit => promise<option<AgeAssuranceServerDataUi.serverData>>,
  float,
) => promise<option<AgeAssuranceServerDataUi.serverData>> = "retry"

// Both redirect surfaces poll independently, with the original mount guard
// and cleanup behavior. The dialog also retains its control dependency.
let usePolling = dependency => {
  let analytics = PostUi.useAnalytics()
  let appviewClient = ListQueryContext.useAppviewClient()
  let polling = React.useRef(false)
  let unmounted = React.useRef(false)
  let (phase, setPhase) = React.useState(() => Verifying)
  React.useEffect3(() => {
    if polling.current {
      None
    } else {
      polling.current = true
      PostUi.metricRaw(analytics, "ageAssurance:redirectDialogOpen", dict{})->ignore
      Wait.wait(
        3000.0,
        retry(
          5.0,
          _ => true,
          async () => {
            if !JsValue.isTruthy(RescriptAtproto.Client.did(appviewClient)) || unmounted.current {
              None
            } else {
              let data = await refetchState({appviewClient: appviewClient})
              switch Nullable.toOption(data) {
              | Some(data) if data.state.status === "assured" => Some(data)
              | _ =>
                JsExn.throw(
                  JsError.make("Polling for age assurance state did not receive assured status"),
                )
              }
            }
          },
          1000.0,
        ),
      )
      ->Promise.then(async data => {
        if (
          JsValue.isTruthy(data) &&
          JsValue.isTruthy(RescriptAtproto.Client.did(appviewClient)) &&
          !unmounted.current
        ) {
          setPhase(_ => Succeeded)
          PostUi.metricRaw(analytics, "ageAssurance:redirectDialogSuccess", dict{})->ignore
        }
      })
      ->JsPromise.catchRaw(_ => {
        if !unmounted.current {
          // A failure in the success metric used to set both booleans. The
          // confirmed success remained visible; preserve that precedence.
          setPhase(
            phase =>
              switch phase {
              | Succeeded => Succeeded
              | _ => ConnectionIssue
              },
          )
          PostUi.metricRaw(analytics, "ageAssurance:redirectDialogFail", dict{})->ignore
        }
      })
      ->ignore
      Some(() => unmounted.current = true)
    }
  }, (analytics, appviewClient, dependency))
  phase
}
