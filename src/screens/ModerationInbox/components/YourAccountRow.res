module Types = InboxModerationTypes
module Lingui = Bindings.Lingui
type props = {item: Types.actionedSubject, unread: bool}

let \"YourAccountRow" = React.component(({item, unread}: props) => {
  let {translate: l} = Lingui.useLingui()
  let action = item.latestAction->Nullable.toOption
  let labels = UseActionedSubjectLabels.useActionedSubjectLabels({
    src: item.src,
    subject: item.subject,
    enforcement: item.enforcement,
    latestAction: ?action,
  })
  let appeal = item.appeal->Nullable.toOption
  let isAccount = Types.hasDid(item.subject)
  let isPost = Types.isPostSubject(item.subject)
  let status = if isAccount && item.enforcement.state == "takendown" {
    Some(l(Lingui.msgTag`Your account is suspended`))
  } else if isAccount && item.enforcement.state == "suspended" {
    Some(l(Lingui.msgTag`Your account is temporarily suspended`))
  } else {
    None
  }
  let newerAction = switch (appeal, action) {
  | (Some(appeal), Some(action))
    if appeal.state == "resolved" && Bindings.JsValue.isTruthy(appeal.resolvedAt) =>
    Bindings.JsDate.parse(action.createdAt) >
    Bindings.JsDate.parse(appeal.resolvedAt->Nullable.toOption->Option.getOr(""))
  | _ => false
  }
  let resolvedAppeal = switch appeal {
  | Some(appeal) =>
    appeal.state == "resolved" && Bindings.JsValue.isTruthy(appeal.resolvedAt) && !newerAction
  | None => false
  }
  let outcome = appeal->Option.flatMap(appeal => appeal.outcome)
  let restored =
    resolvedAppeal &&
    outcome === Some("approved") &&
    appeal->Option.flatMap(appeal => appeal.resolutionAction) === Some("takedownReversed") && (
      isAccount ? !Bindings.JsValue.isTruthy(status) : item.enforcement.state != "removed"
    )
  let unchangedSuspension =
    isAccount &&
    Bindings.JsValue.isTruthy(status) &&
    resolvedAppeal &&
    outcome === Some("denied") &&
    appeal->Option.flatMap(appeal => appeal.appealedAction) === Some("takedown")
  let fallbackToAppeal =
    resolvedAppeal &&
    !Bindings.JsValue.isTruthy(status) &&
    item.enforcement.state != "removed" &&
    switch action {
    | None => true
    | Some(action) =>
      action.kind == "communicationSent" ||
        (outcome === Some("approved") &&
          (action.kind == "contentRemoved" ||
          action.kind == "accountSuspended" ||
          action.kind == "accountTakedown"))
    }
  let appealStatus = switch appeal {
  | Some(appeal) if appeal.state == "pending" => Some(l(Lingui.msgTag`Appeal under review`))
  | Some(appeal)
    if appeal.state == "resolved" &&
      (!newerAction ||
      switch action {
      | None => true
      | Some(action) => !AccountActions.isAppealDecision(action)
      }) =>
    Some(
      if newerAction {
        switch outcome {
        | Some("approved") => l(Lingui.msgTag`Previous appeal approved`)
        | Some("denied") => l(Lingui.msgTag`Previous appeal denied`)
        | _ => l(Lingui.msgTag`Previous appeal resolved`)
        }
      } else if outcome === Some("approved") {
        l(Lingui.msgTag`Appeal approved`)
      } else if unchangedSuspension {
        l(Lingui.msgTag`Appeal reviewed`)
      } else if outcome === Some("denied") {
        l(Lingui.msgTag`Appeal denied`)
      } else {
        l(Lingui.msgTag`Appeal reviewed`)
      },
    )
  | _ => None
  }
  let subject = if (
    Types.hasDid(item.subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(item.subject), "did")) == #string
  ) {
    Some(Types.did(item.subject))
  } else if (
    Types.hasUri(item.subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(item.subject), "uri")) == #string
  ) {
    Some(Types.uri(item.subject))
  } else {
    None
  }
  let rowTitle = if restored {
    Some(
      isAccount
        ? l(Lingui.msgTag`Your account was restored`)
        : isPost
        ? l(Lingui.msgTag`Your removed post has been restored`)
        : l(Lingui.msgTag`Your content was restored`),
    )
  } else if unchangedSuspension {
    Some(l(Lingui.msgTag`Account suspension unchanged`))
  } else if fallbackToAppeal {
    Some(l(Lingui.msgTag`Appeal reviewed`))
  } else {
    switch status {
    | Some(_) => status
    | None => labels->Option.map(labels => labels.subject)
    }
  }
  switch (subject, rowTitle) {
  | (Some(subject), Some(rowTitle))
    if Bindings.JsValue.isTruthy(subject) && Bindings.JsValue.isTruthy(rowTitle) =>
    let useAppealDate = restored || unchangedSuspension || fallbackToAppeal
    let dateEnd = if Bindings.JsValue.isTruthy(status) || useAppealDate {
      None
    } else {
      action->Option.flatMap(action =>
        switch action.reversedAt->Nullable.toOption {
        | Some(date) => Some(date)
        | None => action.expiresAt->Nullable.toOption
        }
      )
    }
    let summary = if appealStatus === Some(rowTitle) {
      None
    } else {
      switch appealStatus {
      | Some(_) => appealStatus
      | None =>
        Bindings.JsValue.isTruthy(status) ? None : labels->Option.flatMap(labels => labels.summary)
      }
    }
    let date = if useAppealDate {
      appeal->Option.flatMap(appeal => appeal.resolvedAt->Nullable.toOption)->Option.getOr("")
    } else if Bindings.JsValue.isTruthy(status) {
      item.updatedAt
    } else {
      switch action->Option.flatMap(action => Types.nullableCreatedAt(action)->Nullable.toOption) {
      | Some(date) => date
      | None => item.updatedAt
      }
    }
    <ReportRow
      subject=rowTitle
      action=?summary
      date={Date.fromString(date)}
      dateEnd=?{dateEnd->Option.filter(Bindings.JsValue.isTruthy)->Option.map(Date.fromString)}
      dateLabel=?{Bindings.JsValue.isTruthy(status) && !useAppealDate
        ? Some(l(Lingui.msgTag`Updated`))
        : None}
      to={PreviewContent.Route({
        screen: "ModerationInboxNoticeDetails",
        params: dict{
          "moderationService": Bindings.JsValue.toUnknown(item.src),
          "subject": Bindings.JsValue.toUnknown(subject),
        },
      })}
      unread
    />
  | _ => React.null
  }
})

let make = \"YourAccountRow"
