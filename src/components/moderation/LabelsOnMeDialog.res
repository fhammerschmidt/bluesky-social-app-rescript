module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module DialogUi = ModerationDialogUi

type props = {
  control: BadgeUi.dialogControl,
  labels: array<UseLabelInfo.label>,
  @as("type") kind: [#account | #content],
}

type labelProps = {
  label: UseLabelInfo.label,
  isSelfLabel: bool,
  showAccountCallout?: bool,
  control: BadgeUi.dialogControl,
  onPressAppeal: option<UseLabelInfo.label> => unit,
}

let \"Label" = React.component((
  {label, isSelfLabel, ?showAccountCallout, control, onPressAppeal}: labelProps,
) => {
  let t = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let {labeler, strings} = UseLabelInfo.useLabelInfo(label)
  let sourceName = DialogUi.sourceName(label, labeler)
  let timeDiff = UseTimeAgo.useGetTimeAgo(Some({future: true}))
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.border,
      Style.Object(t.atoms.border_contrast_low),
      RescriptUi.roundedSm,
      RescriptUi.overflowHidden,
    ])}
  >
    <Bindings.NativeView
      style={Style.Array([RescriptUi.pMd, RescriptUi.gapSm, RescriptUi.flexRow])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
        <RescriptUi.Text
          emoji=true style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textMd])}
        >
          {React.string(strings.name)}
        </RescriptUi.Text>
        <RescriptUi.Text
          emoji=true
          style={Style.Array([Style.Object(t.atoms.text_contrast_medium), RescriptUi.leadingSnug])}
        >
          {React.string(strings.description)}
        </RescriptUi.Text>
        {JsValue.isTruthy(showAccountCallout)
          ? <DialogUi.Admonition kind=#info style={Style.Array([RescriptUi.mtSm])}>
              {Lingui.trans(
                Lingui.msgTag`This label was applied to the entire user account and will appear on all posts.`,
              )}
            </DialogUi.Admonition>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      {!isSelfLabel
        ? <Bindings.NativeView>
            <DialogUi.Button
              variant=#solid
              color=#primary_subtle
              size=#small
              label={translate(Lingui.msgTag`Appeal`)}
              onPress={() => onPressAppeal(Some(label))}
            >
              <DialogUi.ButtonText>{Lingui.trans(Lingui.msgTag`Appeal`)}</DialogUi.ButtonText>
            </DialogUi.Button>
          </Bindings.NativeView>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
    <Divider />
    <Bindings.NativeView
      style={Style.Array([RescriptUi.pxMd, RescriptUi.pySm, Style.Object(t.atoms.bg_contrast_25)])}
    >
      {isSelfLabel
        ? <RescriptUi.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
            {Lingui.trans(Lingui.msgTag`This label was applied by you.`)}
          </RescriptUi.Text>
        : <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.justifyBetween,
              RescriptUi.gapXl,
              Style.Object(dict{"paddingBottom": JsValue.toUnknown(1)}),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.leadingSnug,
                Style.Object(t.atoms.text_contrast_medium),
              ])}
              numberOfLines=1.0
            >
              {Lingui.transWithComponents(
                Lingui.msg({
                  message: Lingui.macroTemplate`Source: <0>${Lingui.Text(sourceName)}</0>`,
                }),
                dict{
                  "0": <DialogUi.InlineLinkText
                    label=sourceName
                    to={DialogUi.makeProfileLink(DialogUi.sourceProfile(label, labeler))}
                    onPress={() => BadgeUi.close(control)}
                  />,
                },
              )}
            </RescriptUi.Text>
            {switch DialogUi.expiration(label) {
            | Some(exp) if JsValue.isTruthy(exp) =>
              <Bindings.NativeView>
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.leadingSnug,
                    RescriptUi.textSm,
                    RescriptUi.italic,
                    Style.Object(t.atoms.text_contrast_medium),
                  ])}
                >
                  {Lingui.trans(
                    Lingui.msgTag`Expires in ${Lingui.Text(
                      timeDiff(UseTimeAgo.Number(Date.now()), Text(exp), Nullable.undefined),
                    )}`,
                  )}
                </RescriptUi.Text>
              </Bindings.NativeView>
            | _ => React.null
            }}
          </Bindings.NativeView>}
    </Bindings.NativeView>
  </Bindings.NativeView>
})

module AppealForm = {
  type props = {
    label: UseLabelInfo.label,
    control: BadgeUi.dialogControl,
    onPressBack: unit => unit,
  }

  @module("#/components/moderation/AppealForm") external make: React.component<props> = "AppealForm"
}

let \"LabelsOnMeDialogInner" = React.component((props: props) => {
  let {translate} = Lingui.useLingui()
  let currentDid = DialogUi.currentDid()
  let (appealingLabel, setAppealingLabel) = Bindings.ReactState.useOptionalDataState(None)
  let {labels, kind, control} = props
  let isAccount = kind === #account
  let containsSelfLabel = React.useMemo2(
    () => labels->Array.some(label => Some(label.src) === currentDid),
    (currentDid, labels),
  )
  <DialogUi.ScrollableInner
    label={isAccount
      ? translate(Lingui.msgTag`The following labels were applied to your account.`)
      : translate(Lingui.msgTag`The following labels were applied to this post.`)}
  >
    {switch appealingLabel {
    | Some(label) => <AppealForm label control onPressBack={() => setAppealingLabel(None)} />
    | None =>
      <>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text2xl,
            RescriptUi.fontBold,
            RescriptUi.pbXs,
            RescriptUi.leadingTight,
          ])}
        >
          {isAccount
            ? Lingui.trans(Lingui.msgTag`Labels on your account`)
            : Lingui.trans(Lingui.msgTag`Labels applied to this post`)}
        </RescriptUi.Text>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
          {containsSelfLabel
            ? Lingui.trans(
                Lingui.msgTag`You may appeal non-self labels if you feel they were placed in error.`,
              )
            : Lingui.trans(
                Lingui.msgTag`You may appeal these labels if you feel they were placed in error.`,
              )}
        </RescriptUi.Text>
        <Bindings.NativeView style={Style.Array([RescriptUi.pyLg, RescriptUi.gapMd])}>
          {React.array(
            labels->Array.map(label =>
              React.jsxKeyed(
                \"Label",
                {
                  label,
                  isSelfLabel: Some(label.src) === currentDid,
                  showAccountCallout: !isAccount && String.startsWith(label.uri, "did:"),
                  control,
                  onPressAppeal: setAppealingLabel,
                },
                ~key=`${label.val}-${label.src}-${label.uri}`,
                (),
              )
            ),
          )}
        </Bindings.NativeView>
      </>
    }}
    <DialogUi.Close />
  </DialogUi.ScrollableInner>
})

let \"LabelsOnMeDialog" = React.component((props: props) =>
  <BadgeUi.DialogOuter control=props.control nativeOptions={{preventExpansion: true}}>
    <DialogUi.Handle />
    {React.jsx(\"LabelsOnMeDialogInner", props)}
  </BadgeUi.DialogOuter>
)

type dialogHook = unit => BadgeUi.dialogControl
@module("#/components/Dialog") external rawDialogHook: dialogHook = "useDialogControl"
let useLabelsOnMeDialogControl = rawDialogHook
let make = \"LabelsOnMeDialog"
