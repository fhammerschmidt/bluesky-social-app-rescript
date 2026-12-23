module Ui = RescriptUi
module Style = Bindings.NativeStyle
module ButtonText = BadgeUi.ButtonText

module Position = {
  type props = {key?: string}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingPosition"
}

module Title = {
  type props = {style: Style.t, children: React.element}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingTitleText"
}

module Description = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingDescriptionText"
}

module Controls = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout") @scope("OnboardingControls")
  external make: React.component<props> = "Portal"
}

module Admonition = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Button = {
  type props = {
    onPress: unit => unit,
    label: string,
    size: [#large],
    color: [#primary | #secondary],
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/lib/constants") @scope(("urls", "website", "blog"))
external findFriendsAnnouncement: string = "findFriendsAnnouncement"

@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"

// These are projections of the actual independent contact flow. They forward
// the existing raw state/action objects without rebuilding contact data.
type flowState = {step: string}
@tag("type") type flowAction = | @as("BACK") Back({})

module Flow = {
  type props = {
    context: [#Onboarding],
    state: flowState,
    dispatch: flowAction => unit,
    onCancel: unit => unit,
    onBack: unit => unit,
  }

  @module("#/components/contacts/FindContactsFlow")
  external make: React.component<props> = "FindContactsFlow"
}

module ScreenTransition = {
  type props = {direction: [#Forward | #Backward], children: React.element}

  @module("#/components/ScreenTransition")
  external make: React.component<props> = "ScreenTransition"
}
