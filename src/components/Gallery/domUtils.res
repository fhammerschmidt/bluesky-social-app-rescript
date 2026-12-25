let editableTags = Set.fromArray(["INPUT", "TEXTAREA", "SELECT"])

let editableRoles = Set.fromArray([
  "textbox",
  "searchbox",
  "combobox",
  "spinbutton",
  "slider",
  "listbox",
  "scrollbar",
])

// This conversion follows the same object/tagName predicate as the TS source.
external asElement: unknown => Bindings.BrowserNavigation.node = "%identity"

let isEditableTarget = target => {
  if (
    !Bindings.JsValue.isTruthy(target) ||
    typeof(target) != #object ||
    !Bindings.JsObject.hasProperty(target, "tagName")
  ) {
    false
  } else {
    let current = ref(Nullable.make(asElement(target)))
    let editable = ref(false)
    while Bindings.JsValue.isTruthy(current.contents) {
      let node = current.contents->Nullable.getUnsafe
      if (
        editableTags->Set.has(Bindings.BrowserNavigation.tagName(node)) ||
          Bindings.BrowserNavigation.isContentEditable(node)
      ) {
        editable := true
        break
      }
      let role = switch Bindings.BrowserNavigation.getAttributeValue(node) {
      | Some(getAttribute) =>
        Bindings.BrowserNavigation.applyAttribute(getAttribute, node, ["role"])
      | None => Nullable.undefined
      }
      if Bindings.JsValue.isTruthy(role) && editableRoles->Set.has(role->Nullable.getUnsafe) {
        editable := true
        break
      }
      current := node->Bindings.BrowserNavigation.parentElement
    }
    editable.contents
  }
}
