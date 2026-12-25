type imageUri = {uri: string, width: float, height: float, altText?: string}
type mediaOptions = {imageUris?: array<imageUri>, openGallery?: bool}
type shortcut = [#camera | #gallery]
type props = {onOpenComposer: mediaOptions => unit, onShortcutPress?: shortcut => unit}
let \"ComposerPromptMediaActions": React.component<props>
let make: React.component<props>
