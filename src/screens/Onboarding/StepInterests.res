module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@get external requiredFeature: PostUi.features => string = "OnboardingInterestsRequiredEnable"
@module("#/logger") @scope("logger") external logInfo: string => unit = "info"
@module("#/logger") @scope("logger") external logError: Bindings.JsPromise.reason => unit = "error"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module Title = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingTitleText"
}

module Button = {
  type props = {
    disabled: bool,
    testID: string,
    variant: [#solid],
    color: [#primary],
    size: [#large],
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ToggleGroup = {
  type props = {
    values: array<string>,
    onChange: array<string> => unit,
    label: string,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module Tooltip = {
  type outerProps = {
    position: [#top],
    visible: bool,
    onVisibleChange: bool => unit,
    children: React.element,
  }

  module Outer = {
    @module("#/components/Tooltip") external make: React.component<outerProps> = "Outer"
  }

  module Target = {
    type props = {children: React.element}
    @module("#/components/Tooltip") external make: React.component<props> = "Target"
  }

  module BubbleText = {
    type props = {label: string, children: React.element}
    @module("#/components/Tooltip") external make: React.component<props> = "BubbleText"
  }
}

type props = {}

let \"StepInterests" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let names = Interests.useInterestsDisplayNames()
  let {state, dispatch} = State.useOnboardingInternalState()
  let (saving, setSaving) = Bindings.ReactState.useBoolState(false)
  let (tooltipVisible, setTooltipVisible) = Bindings.ReactState.useBoolState(false)
  let (selectedInterests, setSelectedInterests) = Bindings.ReactState.useStringArrayState(
    state.interestsStepResults.selectedInterests->Array.map(i => i),
  )
  // Match the source React Compiler cache: feature evaluations can emit telemetry.
  let features = PostUi.features(ax)
  let interestRequired = React.useMemo1(
    () => PostUi.enabled(features, requiredFeature(features)),
    [features],
  )
  let missingRequiredInterest = interestRequired && Array.length(selectedInterests) == 0
  let showMissingInterestTooltip = () => {
    ax->PostUi.metric("onboarding:interests:disabledNextPressed", dict{})
    setTooltipVisible(true)
  }
  let saveInterests = React.useCallback4(() => {
    setSaving(true)
    Bindings.NativeControl.tryCatchSync(
      () => {
        setSaving(false)
        dispatch(State.SetInterestsStepResults({selectedInterests: selectedInterests}))
        dispatch(State.Next({}))
        ax->PostUi.metric(
          "onboarding:interests:nextPressed",
          dict{
            "selectedInterests": Bindings.JsValue.toUnknown(selectedInterests),
            "selectedInterestsLength": Bindings.JsValue.toUnknown(Array.length(selectedInterests)),
          },
        )
      },
      error => {
        logInfo("onboarding: error saving interests")
        logError(error)
      },
    )
  }, (ax, selectedInterests, setSaving, dispatch))
  let continueButton =
    <Button
      disabled={saving || missingRequiredInterest}
      testID="onboardingContinue"
      variant=#solid
      color=#primary
      size=#large
      label={missingRequiredInterest
        ? l(Lingui.msgTag`Choose an interest`)
        : l(Lingui.msgTag`Continue to next step`)}
      onPress={() => saveInterests()}
    >
      <BadgeUi.StyledButtonText
        style={Style.Object(dict{"pointerEvents": Bindings.JsValue.toUnknown("none")})}
      >
        {missingRequiredInterest
          ? Lingui.trans(Lingui.msg({message: "Choose an interest"}))
          : Lingui.trans(Lingui.msg({message: "Continue"}))}
      </BadgeUi.StyledButtonText>
      {saving ? <BadgeUi.SizedButtonIcon icon=loaderIcon /> : Bindings.ReactElements.falseNode}
    </Button>
  <Bindings.NativeView
    style={Style.Array([RescriptUi.alignStart, RescriptUi.gapSm])} testID="onboardingInterests"
  >
    <OnboardingContactsUi.Position />
    <Title>{Lingui.trans(Lingui.msg({message: "What are your interests?"}))}</Title>
    <OnboardingContactsUi.Description>
      {interestRequired
        ? Lingui.trans(
            Lingui.msg({
              message: "Choose at least one. We'll use this to customize your experience. You can change these anytime.",
            }),
          )
        : Lingui.trans(Lingui.msg({message: "We'll use this to help customize your experience."}))}
    </OnboardingContactsUi.Description>
    <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.ptLg])}>
      <ToggleGroup
        values=selectedInterests
        onChange=setSelectedInterests
        label={l(Lingui.msgTag`Select your interests from the options below`)}
      >
        <Bindings.NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.gapMd, RescriptUi.flexWrap])}
        >
          {Interests.interests
          ->Array.map(interest =>
            <InterestsSettingsUi.GroupItem
              key={interest :> string} name=interest label={InterestButton.label(names, interest)}
            >
              <InterestButton interest />
            </InterestsSettingsUi.GroupItem>
          )
          ->React.array}
        </Bindings.NativeView>
      </ToggleGroup>
    </Bindings.NativeView>
    <OnboardingContactsUi.Controls>
      <Bindings.NativeView style={Style.Array([RescriptUi.relative])}>
        {missingRequiredInterest
          ? <Tooltip.Outer position=#top visible=tooltipVisible onVisibleChange=setTooltipVisible>
              <Tooltip.Target>
                <Bindings.NativePressable.RoleAction
                  accessibilityRole=#button
                  accessibilityLabel={l(Lingui.msgTag`Choose an interest`)}
                  accessibilityHint={l(Lingui.msgTag`Choose at least one interest to continue`)}
                  onPress=showMissingInterestTooltip
                >
                  <Bindings.NativeView
                    pointerEvents=#none
                    accessibilityElementsHidden=true
                    importantForAccessibility=#"no-hide-descendants"
                  >
                    {continueButton}
                  </Bindings.NativeView>
                </Bindings.NativePressable.RoleAction>
              </Tooltip.Target>
              <Tooltip.BubbleText label={l(Lingui.msgTag`Choose at least one interest.`)}>
                {Lingui.trans(Lingui.msg({message: "Choose at least one interest."}))}
              </Tooltip.BubbleText>
            </Tooltip.Outer>
          : continueButton}
      </Bindings.NativeView>
    </OnboardingContactsUi.Controls>
  </Bindings.NativeView>
})

let make = \"StepInterests"
