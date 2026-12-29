// A list reference is a React Native list facade, not a generic host node.
@module("react-native")
external findListHandle: ViewsTypes.listMethods => Nullable.t<float> = "findNodeHandle"

let findListNativeTag = list =>
  switch list {
  | Null.Value(list) =>
    switch findListHandle(list) {
    | Nullable.Value(tag) => Null.make(tag)
    | _ => Null.null
    }
  | Null => Null.null
  }
