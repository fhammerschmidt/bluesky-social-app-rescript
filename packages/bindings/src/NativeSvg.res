// SVG root props are open: callers forward accessibility, event and other
// native props, in addition to the known dimensions, style and children.
type props = dict<unknown>
type instance
@module("react-native-svg") external svg: React.component<props> = "default"
@module("react-native-svg") external path: React.component<props> = "Path"
@module("react-native-svg") external circle: React.component<props> = "Circle"
@module("react-native-svg") external rect: React.component<props> = "Rect"
