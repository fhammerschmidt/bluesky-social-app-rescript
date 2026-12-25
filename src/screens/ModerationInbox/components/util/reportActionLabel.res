module Lingui = Bindings.Lingui
type props = {status: string, lastActionTaken?: string, resolutionOutcome?: string}

let getReportActionLabel = ({status, ?lastActionTaken, ?resolutionOutcome}: props) =>
  if resolutionOutcome === Some("noAction") {
    Some(Lingui.msgTag`Reviewed, no action taken`)
  } else {
    switch lastActionTaken {
    | Some(action) if Bindings.JsValue.isTruthy(action) =>
      Some(
        switch action {
        | "contentRemoved" => Lingui.msgTag`Content removed`
        | "contentRestored" => Lingui.msgTag`Content restored`
        | "accountSuspended" => Lingui.msgTag`Account suspended`
        | "accountTakedown" => Lingui.msgTag`Account taken down`
        | "accountRestored" => Lingui.msgTag`Account restored`
        | "labelApplied" => Lingui.msgTag`Label applied`
        | "labelRemoved" => Lingui.msgTag`Label removed`
        | "communicationSent" => Lingui.msgTag`Communication sent`
        | "reportingRestricted" => Lingui.msgTag`Reporting restricted`
        | "credentialsRevoked" => Lingui.msgTag`Credentials revoked`
        | _ => Lingui.msgTag`Action taken`
        },
      )
    | _ if resolutionOutcome === Some("actionTaken") => Some(Lingui.msgTag`Action taken`)
    | _ if status == "pending" => Some(Lingui.msgTag`Awaiting review`)
    | _ if status == "resolved" => Some(Lingui.msgTag`Report resolved`)
    | _ => None
    }
  }
