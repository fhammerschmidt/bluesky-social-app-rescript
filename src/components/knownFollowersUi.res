module Profile = Bindings.ProfileModeration

@unboxed
type pressResult = | @as(undefined) Void | @as(false) False

type onLinkPress = RescriptUi.gestureEvent => pressResult

module Link = {
  type props = {
    label: string,
    onPress: option<onLinkPress>,
    to: string,
    style: Bindings.NativeStyle.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

// Retain the original string path argument; other callers use the array form.
@module("#/lib/routes/links")
external makeProfileLink: (Profile.view, string) => string = "makeProfileLink"
