module Style = Bindings.NativeStyle

module PillText = {
  type props = {numberOfLines: float, emoji: bool, style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module PreviewButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint?: string,
    onPress: RescriptUi.gestureEvent => unit,
    size: [#large],
    color: [#primary | #secondary | #negative_subtle],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module PickerButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/features/profileLinks/state")
external useProfileViewLinks: Bindings.ProfileModeration.view => array<
  ProfileLinkTypes.profileLink,
> = "useProfileViewLinks"

@module("#/components/moderation/ReportDialog")
external useReportDialogControl: unit => BadgeUi.dialogControl = "useReportDialogControl"

@module("react")
external useSelectedLink: Null.t<ProfileLinkTypes.profileLink> => (
  Null.t<ProfileLinkTypes.profileLink>,
  Null.t<ProfileLinkTypes.profileLink> => unit,
) = "useState"

module ReportDialog = {
  type subject = {
    @as("$type") tag: [#"app.bsky.actor.defs#profileLinkView"],
    uri: string,
    cid: string,
    url: string,
  }

  type props = {control: BadgeUi.dialogControl, subject: subject}

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}
