module Style = NativeStyle
module Types = InboxModerationTypes
type props = {data: Types.detail, actions: array<Types.action>}

module AccountAction = {
  type props = {data: Types.detail, action: Types.action, last: bool}

  let \"AccountAction" = React.component(({data, action, last}: props) => {
    let t = RescriptUi.useTheme()
    switch UseActionedSubjectLabels.useActionedSubjectLabels({
      src: data.src,
      subject: data.subject,
      enforcement: data.enforcement,
      latestAction: action,
    }) {
    | None => React.null
    | Some(labels) =>
      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
        <NativeView style={Style.Array([RescriptUi.alignCenter])}>
          <NativeView
            style={Style.Array([
              RescriptUi.mtXs,
              RescriptUi.roundedFull,
              Style.Object(
                last
                  ? dict{
                      "width": JsValue.toUnknown(8),
                      "height": JsValue.toUnknown(8),
                      "borderColor": JsValue.toUnknown(t.palette.primary_500),
                      "borderWidth": JsValue.toUnknown(2),
                    }
                  : dict{
                      "width": JsValue.toUnknown(8),
                      "height": JsValue.toUnknown(8),
                      "backgroundColor": JsValue.toUnknown(RescriptUi.contrast300(t.palette)),
                    },
              ),
            ])}
          />
          {!last
            ? <NativeView
                style={Style.Array([
                  RescriptUi.mtXs,
                  RescriptUi.flex1,
                  RescriptUi.roundedFull,
                  Style.Object(
                    dict{
                      "width": JsValue.toUnknown(2),
                      "minHeight": JsValue.toUnknown(12),
                      "backgroundColor": JsValue.toUnknown(RescriptUi.contrast100(t.palette)),
                    },
                  ),
                ])}
              />
            : ReactElements.falseNode}
        </NativeView>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.gap2xs,
            last ? Style.False : RescriptUi.pbMd,
          ])}
        >
          <RescriptUi.Text
            emoji=true style={Style.Array([RescriptUi.textSm, RescriptUi.fontMedium])}
          >
            {React.string(labels.subject)}
          </RescriptUi.Text>
          {switch labels.summary {
          | Some(summary)
            if (action.kind == "labelApplied" || action.kind == "labelRemoved") &&
              JsValue.isTruthy(summary) =>
            <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textSm])}>
              {React.string(summary)}
            </RescriptUi.Text>
          | _ => React.null
          }}
          {switch action.policies {
          | Nullable.Value(policies) =>
            policies
            ->Array.map(policy =>
              <RescriptUi.Text key={policy.key} emoji=true style={Style.Array([RescriptUi.textSm])}>
                <ModerationDialogUi.InlineLinkText to=policy.link label={policy.displayName}>
                  {React.string(policy.displayName)}
                </ModerationDialogUi.InlineLinkText>
              </RescriptUi.Text>
            )
            ->React.array
          | _ => ReactElements.undefined
          }}
          {JsValue.isTruthy(action.reversedAt)
            ? <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              >
                {Lingui.trans(Lingui.msgTag`Action reversed`)}
              </RescriptUi.Text>
            : React.null}
        </NativeView>
      </NativeView>
    }
  })

  let make = \"AccountAction"
}

let \"AccountActionTimeline" = React.component(({data, actions}: props) => {
  let {translate: l} = Lingui.useLingui()
  if actions->Array.length == 0 {
    React.null
  } else {
    <ContentBlock header={l(Lingui.msgTag`Timeline`)}>
      <NativeView>
        {actions
        ->Array.mapWithIndex((action, index) =>
          <AccountAction
            key={Float.toString(action.id)} data action last={index == actions->Array.length - 1}
          />
        )
        ->React.array}
      </NativeView>
    </ContentBlock>
  }
})

let make = \"AccountActionTimeline"
