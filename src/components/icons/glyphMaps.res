// One font per codegen directory under assets/icons/. The config plugin
// builds these maps from the corresponding SVGs.
@module("../../../assets/nano-icons/nanoicons/icons-ui.glyphmap.json")
external ui: NativeNanoIcons.glyphMap = "default"

@module("../../../assets/nano-icons/nanoicons/icons-brands.glyphmap.json")
external brands: NativeNanoIcons.glyphMap = "default"

@module("../../../assets/nano-icons/nanoicons/icons-community.glyphmap.json")
external community: NativeNanoIcons.glyphMap = "default"

let glyphMaps = dict{"ui": ui, "brands": brands, "community": community}
