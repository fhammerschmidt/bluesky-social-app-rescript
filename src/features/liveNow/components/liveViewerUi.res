module Style = NativeStyle

type status = LiveStatusTypes.status
type embed = LiveStatusTypes.embedView
type dialogContext = {close: (unit => unit) => unit, isWithinDialog: bool}
@module("#/components/Dialog") external useDialogContext: unit => dialogContext = "useDialogContext"

module Handle = {
  type props = {difference: bool}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module ScrollableInner = {
  type props = {
    label: string,
    contentContainerStyle: Style.t,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Hider = {
  type context = {meta: {allowOverride: bool}, setIsContentVisible: bool => unit}
  @module("#/components/moderation/Hider") external useHider: unit => context = "useHider"

  module Outer = {
    type props = {modui: option<ProfileModeration.ui>, children: React.element}
    @module("#/components/moderation/Hider") external make: React.component<props> = "Outer"
  }

  module Mask = {
    type props = {children: React.element}
    @module("#/components/moderation/Hider") external make: React.component<props> = "Mask"
  }

  module Content = {
    type props = {children: React.element}
    @module("#/components/moderation/Hider") external make: React.component<props> = "Content"
  }
}

module Avatar = {
  type props = {
    profile: ProfileModeration.view,
    moderationOpts: ProfileModeration.options,
    disabledPreview: bool,
  }

  @module("#/components/ProfileCardMain") external make: React.component<props> = "Avatar"
}

@module("#/lib/hooks/useOpenLink")
external useOpenLink: unit => (string, bool) => unit = "useOpenLink"

@module("#/state/queries/profile")
external unstableCacheProfileView: (ReactQuery.client, ProfileModeration.view) => unit =
  "unstableCacheProfileView"

type staticClick = {to: string, onPress: RescriptUi.gestureEvent => bool}

@module("#/components/Link")
external createStaticClick: (unit => unit) => staticClick = "createStaticClick"

module InlineLink = {
  type props = {
    label: string,
    to: string,
    onPress: RescriptUi.gestureEvent => bool,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "SimpleInlineLinkText"
}
