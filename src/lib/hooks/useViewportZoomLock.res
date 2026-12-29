let zoomLockedViewport = "width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=1, viewport-fit=cover"

let nonTextInputTypes = Set.fromArray([
  "button",
  "checkbox",
  "color",
  "file",
  "hidden",
  "image",
  "radio",
  "range",
  "reset",
  "submit",
])

let isTextInput = target =>
  switch target {
  | BrowserViewport.Input(input) =>
    BrowserViewport.inputEditable(input) ||
    !(nonTextInputTypes->Set.has(BrowserViewport.inputType(input)))
  | Textarea(_) => true
  | Element(element) => BrowserViewport.isEditable(element)
  | _ => false
  }

type options = {enabled?: bool}

// Preserve pinch zoom except while an editable element has focus on iOS Safari.
let useViewportZoomLock = options => {
  let enabled = switch options {
  | Some({?enabled}: options) => enabled
  | None => Some(true)
  }
  React.useEffect1(() => {
    if !AppEnv.isWebMobileIos || !(enabled->Option.getOr(false)) {
      None
    } else {
      switch BrowserViewport.queryViewport() {
      | Meta(meta) =>
        let originalContent = BrowserViewport.content(meta)
        let onFocus = (event: BrowserViewport.focusEvent) => {
          if isTextInput(event.target) {
            BrowserViewport.setContent(meta, zoomLockedViewport)
          }
        }
        let onBlur = (event: BrowserViewport.focusEvent) => {
          if isTextInput(event.target) {
            BrowserViewport.setContent(meta, originalContent)
          }
        }
        BrowserViewport.addFocusCapture(#focus, onFocus)
        BrowserViewport.addFocusCapture(#blur, onBlur)
        Some(
          () => {
            BrowserViewport.removeFocusCapture(#focus, onFocus)
            BrowserViewport.removeFocusCapture(#blur, onBlur)
            BrowserViewport.setContent(meta, originalContent)
          },
        )
      | _ => None
      }
    }
  }, [enabled])
}
