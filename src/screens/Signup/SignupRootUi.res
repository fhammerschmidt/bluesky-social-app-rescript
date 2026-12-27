module Style = NativeStyle

@module("#/env") external gcpProjectId: float = "GCP_PROJECT_ID"
@module("#/logger") @scope("logger") external logError: JsPromise.reason => unit = "error"

@module("#/lib/constants")
external feedbackFormUrl: {"email": string} => string = "FEEDBACK_FORM_URL"

@module("@bsky.app/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"

module LoggedOutLayout = {
  type props = {
    leadin: string,
    title: string,
    description: string,
    scrollable: bool,
    children: React.element,
  }

  @module("#/view/com/util/layouts/LoggedOutLayout")
  external make: React.component<props> = "LoggedOutLayout"
}

module StepHandle = {
  type props = {}
  @module("#/screens/Signup/StepHandle") external make: React.component<props> = "StepHandle"
}

module StepCaptcha = {
  type props = {}
  @module("#/screens/Signup/StepCaptcha") external make: React.component<props> = "StepCaptcha"
}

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
