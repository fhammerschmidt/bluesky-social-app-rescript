module Lingui = Bindings.Lingui
module Types = InboxModerationTypes

type item = {
  src: string,
  subject: Types.subject,
  enforcement: Types.enforcement,
  latestAction?: Types.action,
}

type labels = {subject: string, summary: option<string>}
@get external nullableName: UseGlobalLabelStrings.strings => Nullable.t<string> = "name"

let useActionedSubjectLabels = (item: item) => {
  let {i18n, translate: l} = Lingui.useLingui()
  let {labelDefs} = UseLabelInfo.useLabelDefinitions()
  let globalLabelStrings = UseGlobalLabelStrings.useGlobalLabelStrings()
  let? Some(action) = item.latestAction->Option.filter(Bindings.JsValue.isTruthy)
  let isAccount = Types.hasDid(item.subject)
  let isPost = Types.isPostSubject(item.subject)
  let policyLabel = switch action.policies
  ->Nullable.toOption
  ->Option.flatMap(policies => Types.first(policies)->Nullable.toOption) {
  | Some(policy) => Types.optionalPolicyName(policy)
  | None => None
  }
  let label =
    action.labels
    ->Nullable.toOption
    ->Option.flatMap(labels => Types.first(labels)->Nullable.toOption)
  let labelDefinition = switch label {
  | Some(label) if Bindings.JsValue.isTruthy(label) =>
    labelDefs
    ->Dict.get(item.src)
    ->Option.filter(Bindings.JsValue.isTruthy)
    ->Option.flatMap(definitions =>
      definitions->Array.find(definition =>
        definition.identifier == label && definition.definedBy === Nullable.make(item.src)
      )
    )
  | _ => None
  }
  let labelName = switch label {
  | Some(label) if Bindings.JsValue.isTruthy(label) =>
    Some(
      switch labelDefinition {
      | Some(definition) =>
        UseLabelInfo.getLabelStrings(Lingui.locale(i18n), globalLabelStrings, definition).name
      | None =>
        switch globalLabelStrings
        ->Dict.get(label)
        ->Option.filter(Bindings.JsValue.isTruthy)
        ->Option.flatMap(strings => nullableName(strings)->Nullable.toOption) {
        | Some(name) => name
        | None => label
        }
      },
    )
  | _ => None
  }
  let summaryLabel = () =>
    switch labelName {
    | Some(labelName) if Bindings.JsValue.isTruthy(labelName) =>
      Some(l(Lingui.msgTag`Label: ${Lingui.Text(labelName)}`))
    | _ => None
    }
  let (subject, summary) = switch action.kind {
  | "contentRemoved" => (
      isPost ? l(Lingui.msgTag`Your post was removed`) : l(Lingui.msgTag`Your content was removed`),
      switch policyLabel {
      | Some(policyLabel) if Bindings.JsValue.isTruthy(policyLabel) =>
        Some(l(Lingui.msgTag`Violates Community Guideline: ${Lingui.Text(policyLabel)}`))
      | _ => None
      },
    )
  | "contentRestored" => (
      isPost
        ? l(Lingui.msgTag`Your post was restored`)
        : l(Lingui.msgTag`Your content was restored`),
      None,
    )
  | "accountRestored" => (l(Lingui.msgTag`Your account was restored`), None)
  | "communicationSent" => (l(Lingui.msgTag`An email was sent about your account`), policyLabel)
  | "labelApplied" => (
      isAccount
        ? l(Lingui.msgTag`A label was added to your account`)
        : isPost
        ? l(Lingui.msgTag`A label was added to your post`)
        : l(Lingui.msgTag`A label was added to your content`),
      summaryLabel(),
    )
  | "accountSuspended" =>
    let subject = l(Lingui.msgTag`Your account was suspended`)
    let summary = switch (policyLabel, action.expiresAt) {
    | (Some(policyLabel), Nullable.Value(expiresAt))
      if Bindings.JsValue.isTruthy(policyLabel) && Bindings.JsValue.isTruthy(expiresAt) =>
      let hours = Math.max(
        0.0,
        Math.round(
          (Bindings.JsDate.parse(expiresAt) - Bindings.JsDate.parse(action.createdAt)) / 3600000.0,
        ),
      )
      let duration = Lingui.pluralText(hours, {one: "# hour", other: "# hours"})
      Some(
        Bindings.JsDate.parse(expiresAt) <= Date.now()
          ? l(Lingui.msgTag`${Lingui.Text(policyLabel)} – ${Lingui.Text(duration)}, now expired`)
          : l(Lingui.msgTag`${Lingui.Text(policyLabel)} – ${Lingui.Text(duration)}`),
      )
    | _ => policyLabel
    }
    (subject, summary)
  | "accountTakedown" => (l(Lingui.msgTag`Your account was suspended`), policyLabel)
  | "reportingRestricted" => (
      l(Lingui.msgTag`Your ability to submit reports was restricted`),
      policyLabel,
    )
  | "credentialsRevoked" => (l(Lingui.msgTag`Your account credentials were revoked`), policyLabel)
  | "labelRemoved" => (
      isAccount
        ? l(Lingui.msgTag`A label was removed from your account`)
        : isPost
        ? l(Lingui.msgTag`A label was removed from your post`)
        : l(Lingui.msgTag`A label was removed from your content`),
      summaryLabel(),
    )
  | _ => (l(Lingui.msgTag`Moderation notice`), None)
  }
  Some({subject, summary})
}
