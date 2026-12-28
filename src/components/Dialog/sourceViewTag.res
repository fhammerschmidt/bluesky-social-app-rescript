// Fabric exposes event targets as either numeric tags or native host objects.
let getNativeViewTag = target =>
  switch typeof(target) {
  | #number =>
    let tag = JsValue.toNumberValue(target)
    JsValue.isSafeInteger(tag) ? Some(tag) : None
  | #string =>
    let text = JsValue.toString(target)
    let tag = JsValue.toNumber(text)
    String.trim(text) !== "" && JsValue.isSafeInteger(tag) ? Some(tag) : None
  | #undefined => None
  | _ if target === JsValue.toUnknown(Nullable.null) => None
  | _ =>
    try {
      let tag = NativeView.findNodeHandleRaw(target)
      typeof(tag) === #number ? Some(JsValue.toNumberValue(tag)) : None
    } catch {
    | _ => None
    }
  }

@get external sourceViewTag: DialogTypes.openOptions => unknown = "sourceViewTag"
@get external currentTarget: DialogTypes.openOptions => unknown = "currentTarget"
@get external target: DialogTypes.openOptions => unknown = "target"

@get @return(nullable)
external nativeEvent: DialogTypes.openOptions => option<DialogTypes.sourceEvent> = "nativeEvent"

@get external nativeTarget: DialogTypes.sourceEvent => unknown = "target"

type props = {
  popover?: DialogTypes.popover,
  nativeSourceViewTag: Nullable.t<float>,
  options: Nullable.t<DialogTypes.openOptions>,
}

let getDialogSourceViewTag = ({?popover, nativeSourceViewTag, options}: props) =>
  switch nativeSourceViewTag {
  | Nullable.Value(tag) => Some(tag)
  | _ =>
    switch options->Nullable.toOption {
    | None => None
    | Some(options) =>
      let source = sourceViewTag(options)
      if typeof(source) === #number {
        Some(JsValue.toNumberValue(source))
      } else if popover->Option.getOr(#never) === #never {
        None
      } else {
        switch getNativeViewTag(currentTarget(options)) {
        | Some(tag) => Some(tag)
        | None =>
          switch getNativeViewTag(target(options)) {
          | Some(tag) => Some(tag)
          | None =>
            nativeEvent(options)->Option.flatMap(event => getNativeViewTag(nativeTarget(event)))
          }
        }
      }
    }
  }
