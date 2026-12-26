type mode = [#story | #image]
type sky = [#day | #night]
type action = [#share | #save]
type outcome = [#done | #notInstalled | #noPermission]
type numbering = {opThreadPostIndex: Nullable.t<float>, opThreadPostCount: Nullable.t<float>}

type params = {
  name: string,
  rkey: string,
  mode?: mode,
  opThreadPostIndex: Nullable.t<float>,
  opThreadPostCount: Nullable.t<float>,
}

type route = {params: params}
type screenProps = {route: route, navigation: ReactNavigation.navigation}

type imageProps = {
  post: RescriptAtproto.PostView.t,
  postNumbering: numbering,
  mode: mode,
  onBack: unit => unknown,
}

type postQuery = {data: Nullable.t<RescriptAtproto.PostView.t>, isError: bool}

@module("#/state/queries/post")
external usePostQuery: RescriptAtproto.AtUri.uriString => postQuery = "usePostQuery"

@module("#/alf/util/useColorModeTheme")
external useThemeName: unit => [#light | #dark | #dim] = "useThemeName"

type subject = {uri: string, authorDid: string, mode: mode}
type successMetric = {uri: string, authorDid: string, mode: mode, sky: sky}

type failureMetric = {
  uri: string,
  authorDid: string,
  mode: mode,
  action: action,
  reason: [#notInstalled | #noPermission | #error],
}

@send
external failed: (PostUi.analytics, [#"share:postImage:failed"], failureMetric) => unknown =
  "metric"

@send
external succeeded: (
  PostUi.analytics,
  [#"share:postImage:share" | #"share:postImage:save"],
  successMetric,
) => unknown = "metric"

type errorPayload = {safeMessage: JsPromise.reason}

@module("#/logger") @scope("logger")
external logError: (string, errorPayload) => unit = "error"

module Button = {
  type props = {
    testID?: string,
    label: string,
    size: [#small | #large],
    variant?: [#ghost],
    color: [#secondary | #primary],
    shape?: [#round],
    disabled?: bool,
    onPress: unit => unknown,
    hitSlop?: RescriptUi.hitSlop,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#lg | #xl], fill?: string, style?: NativeStyle.t}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module SegmentedRoot = {
  type props = {
    @as("type") kind: [#radio],
    label: string,
    style: NativeStyle.t,
    value: sky,
    onChange: sky => unit,
    children: React.element,
  }

  @module("#/components/forms/SegmentedControl") external make: React.component<props> = "Root"
}

module SegmentedItem = {
  type props = {value: sky, label: string, children: React.element}
  @module("#/components/forms/SegmentedControl") external make: React.component<props> = "Item"
}

module SegmentedIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/forms/SegmentedControl") external make: React.component<props> = "ItemIcon"
}

module SegmentedText = {
  type props = {children: React.element}
  @module("#/components/forms/SegmentedControl") external make: React.component<props> = "ItemText"
}

module StoryImage = {
  type props = {
    ref: React.ref<Nullable.t<NativeView.node>>,
    post: RescriptAtproto.PostView.t,
    postNumbering: numbering,
    sky: sky,
    cardOnly: bool,
    onReady: unit => unit,
  }

  @module("#/features/postImage/components/StoryImage")
  external make: React.component<props> = "StoryImage"
}

@get external shadowLg: RescriptUi.themeAtoms => NativeStyle.t = "shadow_lg"

@module("#/lib/media/mediaLibrary")
external requestPermissionsAsync: bool => promise<ExpoMediaLibrary.permissionResponse> =
  "requestPermissionsAsync"

@get external route: screenProps => route = "route"
@get external navigation: screenProps => ReactNavigation.navigation = "navigation"
@get external params: route => params = "params"
@get external name: params => string = "name"
@get external rkey: params => string = "rkey"
@get external mode: params => option<mode> = "mode"
@get external opThreadPostIndex: params => Nullable.t<float> = "opThreadPostIndex"
@get external opThreadPostCount: params => Nullable.t<float> = "opThreadPostCount"
