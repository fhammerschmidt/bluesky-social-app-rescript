type icon = React.component<NativeSvg.props>
type glyphOptions = {glyph: option<string>, layered: bool}

let withNanoGlyph: (icon, glyphOptions) => icon
