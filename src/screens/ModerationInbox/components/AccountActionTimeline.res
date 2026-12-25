module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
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
      <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
        <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter])}>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.mtXs,
              RescriptUi.roundedFull,
              Style.Object(
                last
                  ? dict{
                      "width": Bindings.JsValue.toUnknown(8),
                      "height": Bindings.JsValue.toUnknown(8),
                      "borderColor": Bindings.JsValue.toUnknown(t.palette.primary_500),
                      "borderWidth": Bindings.JsValue.toUnknown(2),
                    }
                  : dict{
                      "width": Bindings.JsValue.toUnknown(8),
                      "height": Bindings.JsValue.toUnknown(8),
                      "backgroundColor": Bindings.JsValue.toUnknown(
                        RescriptUi.contrast300(t.palette),
                      ),
                    },
              ),
            ])}
          />
          {!last
            ? <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.mtXs,
                  RescriptUi.flex1,
                  RescriptUi.roundedFull,
                  Style.Object(
                    dict{
                      "width": Bindings.JsValue.toUnknown(2),
                      "minHeight": Bindings.JsValue.toUnknown(12),
                      "backgroundColor": Bindings.JsValue.toUnknown(
                        RescriptUi.contrast100(t.palette),
                      ),
                    },
                  ),
                ])}
              />
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
        <Bindings.NativeView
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
              Bindings.JsValue.isTruthy(summary) =>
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
          | _ => Bindings.ReactElements.undefined
          }}
          {Bindings.JsValue.isTruthy(action.reversedAt)
            ? <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              >
                {Lingui.trans(Lingui.msgTag`Action reversed`)}
              </RescriptUi.Text>
            : React.null}
        </Bindings.NativeView>
      </Bindings.NativeView>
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
      <Bindings.NativeView>
        {actions
        ->Array.mapWithIndex((action, index) =>
          <AccountAction
            key={Float.toString(action.id)} data action last={index == actions->Array.length - 1}
          />
        )
        ->React.array}
      </Bindings.NativeView>
    </ContentBlock>
  }
})

let make = \"AccountActionTimeline"
