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
external asElement: unknown => BrowserNavigation.node = "%identity"

let isEditableTarget = target => {
  if (
    !JsValue.isTruthy(target) ||
    typeof(target) != #object ||
    !JsObject.hasProperty(target, "tagName")
  ) {
    false
  } else {
    let current = ref(Nullable.make(asElement(target)))
    let editable = ref(false)
    while JsValue.isTruthy(current.contents) {
      let node = current.contents->Nullable.getUnsafe
      if (
        editableTags->Set.has(BrowserNavigation.tagName(node)) ||
          BrowserNavigation.isContentEditable(node)
      ) {
        editable := true
        break
      }
      let role = switch BrowserNavigation.getAttributeValue(node) {
      | Some(getAttribute) => BrowserNavigation.applyAttribute(getAttribute, node, ["role"])
      | None => Nullable.undefined
      }
      if JsValue.isTruthy(role) && editableRoles->Set.has(role->Nullable.getUnsafe) {
        editable := true
        break
      }
      current := node->BrowserNavigation.parentElement
    }
    editable.contents
  }
}
