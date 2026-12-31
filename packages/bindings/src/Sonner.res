// The installed Sonner variants share a callable toast export and open options.
type api
type toastStyles
@unboxed type promiseError = Message(string) | Callback(unknown => string)

type promiseOptions = {
  promise: promise<unknown>,
  success: unknown => string,
  error: promiseError,
  loading: string,
  styles?: {
    @as("loading") loadingStyle?: toastStyles,
    @as("success") successStyle?: toastStyles,
    @as("error") errorStyle?: toastStyles,
  },
}

@get external dismiss: api => string => unknown = "dismiss"
@send external custom: (api, React.element, dict<unknown>) => unknown = "custom"
@module("sonner-native") external nativeApi: api = "toast"
@module("sonner") external webApi: api = "toast"
@module("sonner") external webShow: (React.element, dict<unknown>) => unknown = "toast"

module NativeOutlet = {
  type props = {pauseWhenPageIsHidden: bool, gap: float}
  @module("sonner-native") external make: React.component<props> = "Toaster"
}

module WebOutlet = {
  type props = {position: [#"bottom-left"], gap: float, offset: float, mobileOffset: float}
  @module("sonner") external make: React.component<props> = "Toaster"
}
