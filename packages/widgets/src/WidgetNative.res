type widget<'props> = {updateSnapshot: 'props => unit}
type androidEnvironment = {colorScheme: string}
type iosEnvironment = {colorScheme: string, widgetFamily: string}

// The Expo native registry intentionally stubs Babel's namespace interop
// helper. A fixed-literal require preserves the real module registration
// outside the serialized function, and Metro resolves it statically.
type registry
@val external registryModule: @as("expo-widgets") _ => registry = "require"

@send
external createWidget: (
  registry,
  string,
  ('props, 'environment) => WidgetRuntime.element,
  'props,
) => widget<'props> = "createWidget"

// Keep the original application-side module initialization, without creating
// namespace variables that the separately evaluated registry cannot import.
@val external importSwiftUi: @as("@expo/ui/swift-ui") _ => unit = "require"
@val external importSwiftModifiers: @as("@expo/ui/swift-ui/modifiers") _ => unit = "require"
@val external importCompose: @as("@expo/ui/jetpack-compose") _ => unit = "require"

@val
external importComposeModifiers: @as("@expo/ui/jetpack-compose/modifiers") _ => unit = "require"

@val external importJsxRuntime: @as("react/jsx-runtime") _ => unit = "require"
