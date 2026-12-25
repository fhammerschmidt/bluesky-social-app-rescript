module Types = InboxModerationTypes
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module AtUri = RescriptAtproto.AtUri

type result = {
  header: Lingui.descriptor,
  blockHeader: Lingui.descriptor,
  date: Nullable.t<string>,
  appealResolved: bool,
  appealSummary: Lingui.descriptor,
}

let getNoticeLabels = (data: Types.detail) => {
  let action = Types.firstAction(data.actions, 0)
  let latestDecision = data.actions->Array.find(AccountActions.isAppealDecision)
  let isAccount = Types.hasDid(data.subject)
  let isPost =
    Types.hasUri(data.subject) &&
    AtUri.isUriString(Types.uri(data.subject), {strict: false}) &&
    AtUri.collection(AtUri.make(Types.uri(data.subject))) == "app.bsky.feed.post"
  let isRestoredPost =
    isPost &&
    data.enforcement.state != "removed" &&
    data.actions->Array.some(action =>
      action.kind == "contentRemoved" && JsValue.isTruthy(action.reversedAt)
    )
  let appeal = data.appeal->Nullable.toOption
  let appealResolved = switch appeal {
  | Some(appeal) if appeal.state == "resolved" =>
    switch (appeal.resolvedAt, latestDecision) {
    | (Nullable.Value(resolvedAt), Some(decision)) if JsValue.isTruthy(resolvedAt) =>
      Bindings.JsDate.parse(resolvedAt) >= Bindings.JsDate.parse(decision.createdAt)
    | _ => true
    }
  | _ => false
  }
  let actionType = action->Option.map(action => action.Types.kind)
  let defaultHeader = switch ReportActionLabel.getReportActionLabel({
    status: "",
    lastActionTaken: ?actionType,
  }) {
  | Some(header) => header
  | None => Lingui.msgTag`Moderation notice`
  }
  let defaultAppealSummary = Lingui.msgTag`We reviewed your appeal. The current status of your content or account is shown below.`
  let pending = appeal->Option.map(appeal => appeal.Types.state) === Some("pending")
  let accountRestricted =
    isAccount && (data.enforcement.state == "takendown" || data.enforcement.state == "suspended")
  let (header, appealSummary) = if pending {
    (Lingui.msgTag`Appeal under review`, defaultAppealSummary)
  } else if appealResolved {
    switch appeal->Option.flatMap(appeal => appeal.Types.outcome) {
    | Some("approved") => (
        Lingui.msgTag`Appeal approved`,
        isRestoredPost
          ? Lingui.msgTag`A moderator reviewed your appeal and reversed the original decision. Your post has been restored and is visible again.`
          : Lingui.msgTag`A moderator reviewed your appeal and reversed the original decision.`,
      )
    | Some("denied") => (
        Lingui.msgTag`Appeal denied`,
        Lingui.msgTag`We reviewed your appeal and are keeping our original decision in place.`,
      )
    | _ => (Lingui.msgTag`Appeal resolved`, defaultAppealSummary)
    }
  } else if isAccount && data.enforcement.state == "takendown" {
    (Lingui.msgTag`Your account is suspended`, defaultAppealSummary)
  } else if isAccount && data.enforcement.state == "suspended" {
    (Lingui.msgTag`Your account is temporarily suspended`, defaultAppealSummary)
  } else if (
    action
    ->Option.map(action => action.Types.reversedAt)
    ->Option.getOr(Nullable.undefined)
    ->JsValue.isTruthy
  ) {
    (
      isAccount
        ? Lingui.msgTag`The action against your account was reversed`
        : Lingui.msgTag`The action against your content was reversed`,
      defaultAppealSummary,
    )
  } else if isAccount && actionType === Some("communicationSent") {
    (Lingui.msgTag`An email was sent about your account`, defaultAppealSummary)
  } else {
    let header = switch action {
    | Some({kind: "accountSuspended", expiresAt: Nullable.Value(expiresAt), createdAt})
      if JsValue.isTruthy(expiresAt) =>
      let hours = Math.max(
        0.0,
        Math.round(
          (Bindings.JsDate.parse(expiresAt) - Bindings.JsDate.parse(createdAt)) / 3_600_000.0,
        ),
      )
      Lingui.msgTag`Your account was temporarily suspended for ${Lingui.Text(
        Lingui.pluralText(hours, {one: "# hour", other: "# hours"}),
      )}`
    | Some({kind: "accountTakedown" | "accountSuspended"}) =>
      Lingui.msgTag`Your account was suspended`
    | Some({kind: "contentRemoved"}) =>
      isPost ? Lingui.msgTag`Your post was removed` : Lingui.msgTag`Your content was removed`
    | Some({kind: "labelApplied"}) =>
      isAccount
        ? Lingui.msgTag`A label was added to your account`
        : isPost
        ? Lingui.msgTag`A label was added to your post`
        : Lingui.msgTag`A label was added to your content`
    | _ => defaultHeader
    }
    (header, defaultAppealSummary)
  }
  let blockHeader = if isAccount {
    accountRestricted ? Lingui.msgTag`Limited profile` : Lingui.msgTag`Your account`
  } else if isPost {
    data.enforcement.state == "removed"
      ? Lingui.msgTag`Removed post`
      : isRestoredPost
      ? Lingui.msgTag`Restored post`
      : Lingui.msgTag`Your post`
  } else {
    Lingui.msgTag`Your content`
  }
  let date = if pending {
    appeal->Option.map(appeal => appeal.Types.appealedAt)->Option.getOr(Nullable.undefined)
  } else if appealResolved {
    appeal->Option.map(appeal => appeal.Types.resolvedAt)->Option.getOr(Nullable.undefined)
  } else if accountRestricted {
    AccountActions.currentAccountAction(data, data.actions)
    ->Option.map(action => action.Types.createdAt)
    ->Nullable.fromOption
  } else {
    switch action {
    | Some(action) =>
      switch action.reversedAt {
      | Nullable.Value(value) => Nullable.make(value)
      | _ => Nullable.make(action.createdAt)
      }
    | None => Nullable.undefined
    }
  }
  {header, blockHeader, date, appealResolved, appealSummary}
}
