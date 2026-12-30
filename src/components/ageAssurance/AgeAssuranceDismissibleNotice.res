module Style = NativeStyle
type props = {style?: Style.t}

@react.componentWithProps
let make = ({?style}: props) => {
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let aa = AgeAssuranceUi.useAgeAssurance()
  let nux = switch NuxQueries.useNux(
    NuxQueries.\"Nux"->Dict.getUnsafe("AgeAssuranceDismissibleNotice"),
  ) {
  | NuxQueries.Resolved({nux}) => nux
  | _ => None
  }
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  let mutation = NuxQueries.useSaveNux()
  let save = mutation.mutate
  let variables = mutation.variables
  let hidden = JsValue.isTruthy(variables)
  if (
    aa.state.access == aa.access.full ||
    JsValue.isTruthy(aa.state.lastInitiatedAt) ||
    hidden ||
    switch nux {
    | Some(nux) => nux.completed
    | _ => false
    }
  ) {
    React.null
  } else {
    <NativeView ?style>
      {switch aa.state.error {
      | Some(#config) => <AgeAssuranceErrors />
      | _ =>
        <NativeView>
          <AgeAssuranceAdmonition>{React.string(copy.notice)}</AgeAssuranceAdmonition>
          <AgeAssuranceUi.DismissNoticeButton
            label={translate(Lingui.msgTag`Don't show again`)}
            size=#tiny
            variant=#solid
            color=#secondary_inverted
            shape=#round
            onPress={() => {
              save({
                id: NuxQueries.\"Nux"->Dict.getUnsafe("AgeAssuranceDismissibleNotice"),
                completed: true,
                data: None,
              })->ignore
              PostUi.metricEvent(
                analytics,
                MetricEvent.ageAssuranceDismissSettingsNotice,
                {},
              )->ignore
            }}
            style={Style.Array([
              RescriptUi.absolute,
              Style.Object(dict{"top": JsValue.toUnknown(12), "right": JsValue.toUnknown(12)}),
            ])}
          >
            <AgeAssuranceUi.ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
          </AgeAssuranceUi.DismissNoticeButton>
        </NativeView>
      }}
    </NativeView>
  }
}

let \"AgeAssuranceDismissibleNotice" = make
