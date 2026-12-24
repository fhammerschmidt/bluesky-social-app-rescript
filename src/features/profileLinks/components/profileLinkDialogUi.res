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

module LabelText = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "LabelText"
}

module SortablePills = {
  type item = {key: string, label: string, node: React.element, ghost: React.element}

  type props = {
    items: array<item>,
    onReorder: array<string> => unit,
    onDragStateChange: option<bool => unit>,
    trailing: React.element,
  }

  @module("#/features/profileLinks/components/SortablePills")
  external make: React.component<props> = "SortablePills"
}

module LinkFormDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    link: Nullable.t<ProfileLinkTypes.profileLink>,
    existingUrls: array<string>,
    onSave: ProfileLinkTypes.profileLink => unit,
    onRemove: option<unit => unit>,
  }

  @module("#/features/profileLinks/components/LinkFormDialog")
  external make: React.component<props> = "LinkFormDialog"
}

type accessibilityAction = {name: string, label: string}
type accessibilityEvent = {nativeEvent: {"actionName": string}}

module AddButton = {
  type props = {
    testID: string,
    label: string,
    size: [#small],
    color: [#secondary],
    variant: [#outline],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module StyledButtonText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

type haptics = {tap: unit => unit, longPress: unit => unit}
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@module("#/env") external isNative: bool = "IS_NATIVE"
type followLinkOptions = {to: string, displayText: string, shouldProxy: bool}
type followLink = {onPress: RescriptUi.gestureEvent => unit}
@module("#/components/Link") external useLink: followLinkOptions => followLink = "useLink"

module MoreButton = {
  type props = {
    testID: string,
    label: string,
    size: [#small],
    color: [#secondary],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
