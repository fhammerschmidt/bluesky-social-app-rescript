module Style = NativeStyle

type props = {
  hideNext?: bool,
  showRetry?: bool,
  isLoading?: bool,
  isNextDisabled?: bool,
  onBackPress: unit => unit,
  onNextPress?: unit => unit,
  onRetryPress?: unit => unit,
  overrideNextText?: string,
}

module Button = {
  type props = {
    testID?: string,
    label: string,
    variant: [#solid],
    color: [#primary | #secondary],
    size: [#large],
    disabled?: bool,
    onPress?: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@react.componentWithProps
let make = (
  {
    ?hideNext,
    ?showRetry,
    ?isLoading,
    ?isNextDisabled,
    onBackPress,
    ?onNextPress,
    ?onRetryPress,
    ?overrideNextText,
  }: props,
) => {
  let {translate} = Lingui.useLingui()
  let loading = Option.getOr(isLoading, false)
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.justifyBetween,
      RescriptUi.pbLg,
      RescriptUi.pt3xl,
    ])}
  >
    <Button
      label={translate(Lingui.msgTag`Go back to previous step`)}
      variant=#solid
      color=#secondary
      size=#large
      onPress=onBackPress
    >
      <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Back`)}</BadgeUi.ButtonText>
    </Button>
    {switch (hideNext, showRetry) {
    | (Some(true), _) => React.null
    | (_, Some(true)) =>
      <Button
        label={translate(Lingui.msgTag`Press to retry`)}
        variant=#solid
        color=#primary
        size=#large
        onPress=?onRetryPress
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Retry`)}</BadgeUi.ButtonText>
        {loading ? <BadgeUi.SizedButtonIcon icon=SettingsUtilityUi.loaderIcon /> : React.null}
      </Button>
    | _ =>
      let disabled = loading ? Some(true) : isNextDisabled
      <Button
        testID="nextBtn"
        label={translate(Lingui.msgTag`Continue to next step`)}
        variant=#solid
        color=#primary
        size=#large
        ?disabled
        onPress=?onNextPress
      >
        <BadgeUi.ButtonText>
          {switch overrideNextText {
          | Some(text) if text !== "" => React.string(text)
          | _ => Lingui.trans(Lingui.msgTag`Next`)
          }}
        </BadgeUi.ButtonText>
        {loading ? <BadgeUi.SizedButtonIcon icon=SettingsUtilityUi.loaderIcon /> : React.null}
      </Button>
    }}
  </NativeView>
}

let \"BackNextButtons" = make
