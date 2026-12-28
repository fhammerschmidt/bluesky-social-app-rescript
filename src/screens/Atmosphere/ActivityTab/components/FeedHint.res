module Style = NativeStyle

module Button = {
  type props = {
    testID: string,
    label: string,
    color: [#secondary],
    size: [#tiny],
    shape: [#round],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

let id = NuxQueries.\"Nux"->Dict.getUnsafe("AtmosphereActivityFeedHint")

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let nux = NuxQueries.useNux(id)
  let {mutate: saveNux, variables} = NuxQueries.useSaveNux()
  switch nux {
  | NuxQueries.Resolved({nux})
    if !(nux->Option.mapOr(false, nux => nux.completed)) && !JsValue.isTruthy(variables) =>
    <NativeView
      testID="activityFeedHint"
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignStart,
        RescriptUi.gapSm,
        RescriptUi.plLg,
        RescriptUi.prSm,
        RescriptUi.ptLg,
      ])}
    >
      <NativeView style={Style.Object(dict{"marginTop": JsValue.toUnknown(1.0)})}>
        {React.jsx(
          SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded_Filled",
          dict{
            "size": JsValue.toUnknown("sm"),
            "fill": JsValue.toUnknown(theme.palette.primary_500),
          },
        )}
      </NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(
          Lingui.msg({
            message: "This feed is built from who you follow. Follow more to see their content here.",
          }),
        )}
      </RescriptUi.Text>
      <Button
        testID="activityFeedHintDismiss"
        label={translate(Lingui.msgTag`Dismiss`)}
        color=#secondary
        size=#tiny
        shape=#round
        style={Style.Array([
          RescriptUi.bgTransparent,
          Style.Object(dict{"marginTop": JsValue.toUnknown(-3.0)}),
        ])}
        onPress={() => saveNux({id, completed: true, data: None})}
      >
        <ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
      </Button>
    </NativeView>
  | _ => React.null
  }
}

let \"FeedHint" = make
