module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external prMd: Style.t = "pr_md"
@module("#/alf") @scope("atoms") external pb2xs: Style.t = "pb_2xs"
@module("#/alf") @scope(("tokens", "space")) external spaceMd: float = "md"
@module("#/alf") @scope(("tokens", "space")) external spaceLg: float = "lg"

@module("#/state/queries/messages/get-unread-counts")
external unreadCap: float = "UNREAD_REQUEST_CAP"

@module("#/components/Link") external rawLink: React.component<dict<unknown>> = "Link"

module Link = {
  type props = {
    label: string,
    to: string,
    action: option<[#navigate | #push]>,
    size: [#small],
    variant?: [#solid | #ghost],
    color: [#primary_subtle | #secondary],
    shape?: [#default | #round],
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module ButtonText = {
  type props = {style?: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size?: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@val external undefinedElement: React.element = "undefined"

module SkeletonCircle = {
  type props = {size: float}
  @module("#/components/Skeleton") external make: React.component<props> = "Circle"
}

module SkeletonCol = {
  type props = {style?: Style.t, children: React.element}
  @module("#/components/Skeleton") external make: React.component<props> = "Col"
}

module SkeletonRow = {
  @module("#/components/Skeleton") external make: React.component<SkeletonCol.props> = "Row"
}

module SkeletonText = {
  type props = {style: Style.t, blend?: bool}
  @module("#/components/Skeleton") external make: React.component<props> = "Text"
}

module Spacer = {
  type props = {style: Style.t, @as("aria-hidden") ariaHidden: bool, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module ChatListItem = {
  type props = {convo: DmLexicon.convo, showMenu: bool, children: React.element}
  @module("./ChatListItem") external make: React.component<props> = "ChatListItem"
}

module ItemPortal = {
  type props = {children: React.element}

  @module("./ChatListItem") @scope("ChatListItemPortal")
  external make: React.component<props> = "Portal"
}

type requester = {requestedAt: Nullable.t<string>}

type outgoing = {
  owner: Profile.view,
  memberCount: float,
  name: string,
  convoId: string,
  viewer: Nullable.t<requester>,
}

module Basic = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    confirmButtonCta: string,
    onConfirm: unit => unit,
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}
