type props = {style?: NativeStyle.t}
@get external style: props => NativeStyle.t = "style"

@react.componentWithProps
let make = (props: props) => {
  let {translate} = Lingui.useLingui()
  <AgeAssuranceUi.Admonition.Outer kind=#error style={style(props)}>
    <AgeAssuranceUi.Admonition.Row>
      <AgeAssuranceUi.Admonition.Icon />
      <AgeAssuranceUi.Admonition.Content>
        <AgeAssuranceUi.Admonition.Text>
          {React.jsx(
            Lingui.transComponent,
            Lingui.msgTag`We were unable to load the age assurance configuration for your region, probably due to a network error. Some content and features may be unavailable temporarily. Please try again later.`,
          )}
        </AgeAssuranceUi.Admonition.Text>
      </AgeAssuranceUi.Admonition.Content>
      <AgeAssuranceUi.Admonition.Button
        color=#negative_subtle
        label={translate(Lingui.msgTag`Retry`)}
        onPress={() => AgeAssuranceUi.refetchConfig()->JsPromise.catchRaw(_ => ())}
      >
        <BadgeUi.ButtonText>
          {React.jsx(Lingui.transComponent, Lingui.msgTag`Retry`)}
        </BadgeUi.ButtonText>
        <AgeAssuranceUi.ButtonIcon
          icon=SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"
        />
      </AgeAssuranceUi.Admonition.Button>
    </AgeAssuranceUi.Admonition.Row>
  </AgeAssuranceUi.Admonition.Outer>
}

let \"AgeAssuranceConfigUnavailableError" = make
