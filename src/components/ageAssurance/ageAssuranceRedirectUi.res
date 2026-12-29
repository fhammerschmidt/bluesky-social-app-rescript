module Style = NativeStyle

type control = {
  control: BadgeUi.dialogControl,
  value?: AgeAssuranceRedirectCore.state,
  @as("open") open_: AgeAssuranceRedirectCore.state => unit,
  clear: unit => unit,
}

type controlsContext = {ageAssuranceRedirectDialogControl: control}

@module("#/components/dialogs/GlobalDialogControls")
external useGlobalDialogsControl: unit => controlsContext = "useGlobalDialogsControlContext"

module Loader = {
  type props = {size: [#md | #lg]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

type platformStyle = {web: Style.t, @as("default") defaultValue: Style.t}
@module("#/alf") external platformStyle: platformStyle => Style.t = "platform"
