// The Fabric Codegen declaration remains the TS IDL. These are the fields
// the application uses; the native wrappers forward additional ViewProps.
type props = {
  scrollViewTag: Null.t<int>,
  refreshing?: bool,
  onRefresh?: unit => promise<unit>,
  children?: React.element,
}

type androidOverride = {pointerEvents: [#"box-none"], children: option<React.element>}
type iosOverride = {style: {flex: int}, children: option<React.element>}

@module("./ScrollForwarderViewNativeComponent")
external nativeView: React.component<dict<unknown>> = "default"

@val @scope("Object")
external androidProps: (@as(json`{}`) _, props, androidOverride) => dict<unknown> = "assign"

@val @scope("Object")
external iosProps: (@as(json`{}`) _, props, iosOverride) => dict<unknown> = "assign"
