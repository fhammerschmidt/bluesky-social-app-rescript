module Lingui = Bindings.Lingui
module Ui = RescriptUi
module A = AddMembersFlowUi
type props = {details?: string}
@module("#/components/Dialog") external dialogClose: React.component<dict<unknown>> = "Close"

module ErrorScreen = {
  type props = {title: string, message: string, details: option<string>}
  @module("#/view/com/util/error/ErrorScreen") external make: React.component<props> = "ErrorScreen"
}

let \"GifPickerErrorBoundary" = ({?details}: props) => {
  let l = Lingui.useLingui().translate
  let control = A.useDialogContext()
  <BadgeUi.DialogScrollableInner
    style={Ui.gapMd}
    label={l(
      Lingui.msg({
        message: "An error has occurred",
        comment: "Accessibility label for the dialog shown when the GIF picker hits an unexpected runtime error and falls back to its error boundary.",
      }),
    )}
  >
    {React.jsx(dialogClose, dict{})}
    <ErrorScreen
      title={l(
        Lingui.msg({
          message: "Oh no!",
          comment: "Title of the error screen shown when the GIF picker crashes unexpectedly.",
        }),
      )}
      message={l(
        Lingui.msg({
          message: "There was an unexpected issue in the application. Please let us know if this happened to you!",
          comment: "Body of the error screen shown when the GIF picker crashes unexpectedly. Encourages the user to report the issue.",
        }),
      )}
      details
    />
    <BadgeUi.DialogButton
      label={l(
        Lingui.msg({
          message: "Close dialog",
          comment: "Accessibility label for the button that dismisses the GIF picker error dialog.",
        }),
      )}
      onPress={() => control->BadgeUi.close}
      color=#primary
      size=#large
    >
      <BadgeUi.ButtonText>
        {Lingui.trans(
          Lingui.msg({
            message: "Close",
            comment: "Visible label of the button that dismisses the GIF picker error dialog.",
          }),
        )}
      </BadgeUi.ButtonText>
    </BadgeUi.DialogButton>
  </BadgeUi.DialogScrollableInner>
}

let \"GifPickerErrorBoundary" = React.component(\"GifPickerErrorBoundary")
