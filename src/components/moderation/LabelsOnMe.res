module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module DialogUi = ModerationDialogUi
type props = {labels: Nullable.t<array<UseLabelInfo.label>>, size?: DialogUi.size, style?: Style.t}
@get external rawStyle: props => Style.t = "style"

let \"LabelsOnMe" = React.component((props: props) => {
  let {translate} = Lingui.useLingui()
  let {?currentAccount} = BadgeUi.useSession()
  let control = LabelsOnMeDialog.useLabelsOnMeDialogControl()
  switch (props.labels, currentAccount) {
  | (Nullable.Value(labels), Some(account)) if Bindings.JsValue.isTruthy(account) =>
    let labels = Moderation.filterUserFacingLabels(labels, Some(account.did))
    if Array.length(labels) == 0 {
      React.null
    } else {
      <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, rawStyle(props)])}>
        <LabelsOnMeDialog control labels kind=#account />
        <DialogUi.Button
          variant=#solid
          color=#secondary
          size={Bindings.JsValue.isTruthy(props.size) ? props.size->Option.getOr(#small) : #small}
          label={translate(Lingui.msgTag`View information about these labels`)}
          onPress={() => BadgeUi.openDialog(control)}
        >
          <DialogUi.ButtonIcon
            position=#left icon={SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded"}
          />
          <DialogUi.ButtonText style={Style.Array([RescriptUi.leadingSnug])}>
            {Lingui.trans(
              Lingui.msg({
                message: Lingui.pluralText(
                  labels->Array.length->Int.toFloat,
                  {one: "# account label", other: "# account labels"},
                ),
              }),
            )}
          </DialogUi.ButtonText>
        </DialogUi.Button>
      </Bindings.NativeView>
    }
  | _ => React.null
  }
})

let make = \"LabelsOnMe"
