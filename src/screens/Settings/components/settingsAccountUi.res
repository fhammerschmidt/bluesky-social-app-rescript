module Style = Bindings.NativeStyle

type account = {
  did: string,
  email: Nullable.t<string>,
  emailConfirmed: Nullable.t<bool>,
  emailAuthFactor: Nullable.t<bool>,
}

type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

type profileQueryOptions = {did: option<string>}
type profileQuery = {data: Nullable.t<Bindings.ProfileModeration.view>}

@module("#/state/queries/profile")
external useProfileQuery: profileQueryOptions => profileQuery = "useProfileQuery"

type passwordQuery = {data: Nullable.t<array<RescriptAtproto.AppPasswords.t>>, error: unknown}

@module("#/state/queries/app-passwords")
external useAppPasswordsQuery: unit => passwordQuery = "useAppPasswordsQuery"

type declaration = {allowSubscriptions: Nullable.t<string>}
type declarationData = {value: Nullable.t<declaration>}
type declarationQuery = {data: Nullable.t<declarationData>, isPending: bool, isError: bool}

@module("#/state/queries/activity-subscriptions")
external useNotificationDeclarationQuery: unit => declarationQuery =
  "useNotificationDeclarationQuery"

type emailScreenId
type emailScreen = {id: emailScreenId}
type emailControl
@send external openEmail: (emailControl, emailScreen) => unit = "open"

@module("#/components/dialogs/EmailDialog")
external useEmailDialogControl: unit => emailControl = "useEmailDialogControl"

@module("#/components/dialogs/EmailDialog") @scope("EmailDialogScreenID")
external verifyEmail: emailScreenId = "Verify"

@module("#/components/dialogs/EmailDialog") @scope("EmailDialogScreenID")
external updateEmail: emailScreenId = "Update"

type controlProps = {control: BadgeUi.dialogControl}
type emptyProps = {key?: string}
type childrenProps = {children: React.element}

module BirthDateSettingsDialog = {
  @module("#/components/dialogs/BirthDateSettings")
  external make: React.component<controlProps> = "BirthDateSettingsDialog"
}

module ChangeHandleDialog = {
  @module("#/screens/Settings/components/ChangeHandleDialog")
  external make: React.component<controlProps> = "ChangeHandleDialog"
}

module ChangePasswordDialog = {
  @module("#/screens/Settings/components/ChangePasswordDialog")
  external make: React.component<controlProps> = "ChangePasswordDialog"
}

module ExportCarDialog = {
  @module("#/screens/Settings/components/ExportCarDialog")
  external make: React.component<controlProps> = "ExportCarDialog"
}

module DeactivateAccountDialog = {
  @module("#/screens/Settings/components/DeactivateAccountDialog")
  external make: React.component<controlProps> = "DeactivateAccountDialog"
}

module DeleteAccountDialog = {
  type props = {control: BadgeUi.dialogControl, deactivateDialogControl: BadgeUi.dialogControl}

  @module("#/screens/Settings/components/DeleteAccountDialog")
  external make: React.component<props> = "DeleteAccountDialog"
}

module AgeAssuranceAccountCard = {
  type props = {style: Style.t}

  @module("#/components/ageAssurance/AgeAssuranceAccountCard")
  external make: React.component<props> = "AgeAssuranceAccountCard"
}

module Email2FAToggle = {
  @module("#/screens/Settings/components/Email2FAToggle")
  external make: React.component<emptyProps> = "Email2FAToggle"
}

module AlgoVisibilityOptOut = {
  @module("#/screens/Settings/components/AlgoVisibilityOptOut")
  external make: React.component<emptyProps> = "AlgoVisibilityOptOut"
}

module PwiOptOut = {
  @module("#/screens/Settings/components/PwiOptOut")
  external make: React.component<emptyProps> = "PwiOptOut"
}

module Admonition = {
  module Outer = {
    type props = {@as("type") kind: [#tip], style: Style.t, children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Outer"
  }

  module Row = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Row"
  }

  module Icon = {
    @module("#/components/Admonition") external make: React.component<emptyProps> = "Icon"
  }

  module Content = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Content"
  }

  module Text = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Text"
  }
}

module InlineLinkText = {
  type props = {label: string, to: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external flex0: Style.t = "flex_0"
@module("#/alf") @scope("atoms") external myXs: Style.t = "my_xs"
@module("#/alf") @scope("atoms") external mxLg: Style.t = "mx_lg"
@module("#/alf") @scope("atoms") external roundedMd: Style.t = "rounded_md"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external pbMd: Style.t = "pb_md"
