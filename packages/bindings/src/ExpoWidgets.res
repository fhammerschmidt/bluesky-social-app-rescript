// Widget layouts are serialized by Expo's Babel plugin, then evaluated in a
// separate runtime. The native widget object retains the same props contract.
type widget<'props> = {updateSnapshot: 'props => unit}
type androidEnvironment = {colorScheme: string}
type iosEnvironment = {colorScheme: string, widgetFamily: string}

@module("expo-widgets")
external createWidget: (string, ('props, 'environment) => React.element, 'props) => widget<'props> =
  "createWidget"
