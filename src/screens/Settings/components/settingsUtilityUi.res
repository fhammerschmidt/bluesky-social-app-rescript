module Style = Bindings.NativeStyle

type deleteMutation = {mutateAsync: RescriptAtproto.AppPasswords.revoke => promise<unit>}

@module("#/state/queries/app-passwords")
external useAppPasswordDeleteMutation: unit => deleteMutation = "useAppPasswordDeleteMutation"

@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"

type dateOptions = {
  year: [#numeric],
  month: [#numeric],
  day: [#numeric],
  hour: [#"2-digit"],
  minute: [#"2-digit"],
}

@module("#/lib/strings/time")
external formatDateTime: (Bindings.Lingui.i18n, string, dateOptions) => string = "formatDateTime"

@module("#/components/Toast") external showToast: string => unit = "show"

module ErrorScreen = {
  type props = {title: string, message: string, details: string}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

module EmptyState = {
  type props = {icon: TEMPLATE.icon, message: string}
  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module AddPasswordDialog = {
  type props = {control: BadgeUi.dialogControl, passwords: array<string>}

  @module("#/screens/Settings/components/AddAppPasswordDialog")
  external make: React.component<props> = "AddAppPasswordDialog"
}

module Button = {
  type props = {
    label: string,
    size: [#small | #large],
    color: [#primary | #negative],
    variant: [#solid | #ghost],
    shape?: [#square],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module DeletePrompt = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    onConfirm: unit => promise<unit>,
    confirmButtonCta: string,
    confirmButtonColor: [#negative],
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

@get external yellow: RescriptUi.palette => string = "yellow"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external pxMd: Style.t = "px_md"
@module("#/alf") @scope("atoms") external bgTransparent: Style.t = "bg_transparent"
@module("#/alf") @scope("atoms") external py4xl: Style.t = "py_4xl"

@module("#/env") external appVersion: string = "APP_VERSION"
@module("#/env") external appMetadata: string = "APP_METADATA"
@module("#/env") external bundleDate: float = "BUNDLE_DATE"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/lib/constants") external statusPageUrl: string = "STATUS_PAGE_URL"
@module("#/analytics/identifiers") external getDeviceId: unit => Nullable.t<string> = "getDeviceId"

@module("#/storage/hooks/demo-mode")
external useDemoMode: unit => (bool, bool => unit) = "useDemoMode"

@module("#/storage/hooks/dev-mode") external useDevMode: unit => (bool, bool => unit) = "useDevMode"

@module("#/state/gallery")
external purgeTemporaryImageFiles: unit => unit = "purgeTemporaryImageFiles"

@module("#/lib/media/video/videoCleanup")
external purgeCompressedVideos: unit => unit = "purgeCompressedVideos"

module SendErrorReportDialog = {
  type props = {control: BadgeUi.dialogControl}

  @module("#/components/SendErrorReportDialog")
  external make: React.component<props> = "SendErrorReportDialog"
}

module OTAInfo = {
  @module("#/screens/Settings/components/OTAInfo")
  external make: React.component<SettingsScreenUi.emptyProps> = "OTAInfo"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"
