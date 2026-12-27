module Style = NativeStyle

@module("#/logger") @scope("logger") external logError: JsPromise.reason => unit = "error"

@module("#/lib/constants")
external feedbackFormUrl: {"email": string} => string = "FEEDBACK_FORM_URL"

@module("@bsky.app/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"

module LinearGradientBackground = {
  type props = {style: Style.t, children: React.element}

  @module("#/components/LinearGradientBackground")
  external make: React.component<props> = "LinearGradientBackground"
}

module AppLanguageDropdown = {
  type props = {}

  @module("#/components/AppLanguageDropdown")
  external make: React.component<props> = "AppLanguageDropdown"
}
