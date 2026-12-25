module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module HeaderSlot = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout") @scope("OnboardingHeaderSlot")
  external make: React.component<props> = "Portal"
}

module Button = {
  type props<'result> = {
    key?: string,
    testID?: string,
    disabled: bool,
    variant?: [#ghost],
    color: [#secondary | #primary],
    size: [#small | #large],
    label: string,
    onPress: unit => 'result,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

type props = {
  finishOnboarding: unit => promise<unit>,
  saving: bool,
  state: State.state,
}

let make = React.component(({finishOnboarding, saving, state}: props) => {
  let (subStep, setSubStep) = Bindings.ReactState.useIntState(0)
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {gtMobile} = RescriptUi.useBreakpoints()

  let onPress = () => {
    if subStep == 2 {
      finishOnboarding()->ignore
    } else if subStep == 1 {
      setSubStep(2)
      ax->PostUi.metric("onboarding:valueProp:stepTwo:nextPressed", dict{})
    } else if subStep == 0 {
      setSubStep(1)
      ax->PostUi.metric("onboarding:valueProp:stepOne:nextPressed", dict{})
    }
  }

  <>
    {!gtMobile
      ? <HeaderSlot>
          <Button
            disabled=saving
            variant=#ghost
            color=#secondary
            size=#small
            label={l(Lingui.msgTag`Skip introduction and start using your account`)}
            onPress={() => {
              ax->PostUi.metric("onboarding:valueProp:skipPressed", dict{})
              finishOnboarding()->ignore
            }}
            style={Style.Array([RescriptUi.bgTransparent])}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Skip"}))}</BadgeUi.ButtonText>
          </Button>
        </HeaderSlot>
      : Bindings.ReactElements.falseNode}

    <ValuePropositionPager
      step=subStep setStep={ss => setSubStep(ss)} avatarUri=?{state.profileStepResults.imageUri}
    />

    <OnboardingContactsUi.Controls>
      <Bindings.NativeView
        style={gtMobile ? Style.Array([RescriptUi.gapMd, RescriptUi.flexRow]) : Style.False}
      >
        {gtMobile && (ContactDiscoveryUi.isWeb ? subStep != 2 : true)
          ? <Button
              disabled=saving
              color=#secondary
              size=#large
              label={l(Lingui.msgTag`Skip introduction and start using your account`)}
              onPress={() => finishOnboarding()}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Skip"}))}</BadgeUi.ButtonText>
            </Button>
          : Bindings.ReactElements.falseNode}
        <Button
          testID="onboardingFinish"
          disabled=saving
          key={state.activeStep :> string}
          color=#primary
          size=#large
          label={subStep == 2
            ? l(Lingui.msgTag`Complete onboarding and start using your account`)
            : l(Lingui.msgTag`Next`)}
          onPress
        >
          <BadgeUi.ButtonText>
            {saving
              ? Lingui.trans(Lingui.msg({message: "Finalizing"}))
              : subStep == 2
              ? Lingui.trans(Lingui.msg({message: "Let's go!"}))
              : Lingui.trans(Lingui.msg({message: "Next"}))}
          </BadgeUi.ButtonText>
          {subStep == 2
            ? <BadgeUi.SizedButtonIcon
                icon={saving ? loaderIcon : SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"}
              />
            : Bindings.ReactElements.falseNode}
        </Button>
      </Bindings.NativeView>
    </OnboardingContactsUi.Controls>
  </>
})

let \"ValueProposition" = make
