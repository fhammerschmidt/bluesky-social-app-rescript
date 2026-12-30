type icon = React.component<NativeSvg.props>
type glyphOptions = {glyph: option<string>, layered: bool}

// Web keeps SVGs: they paint with the first render rather than waiting on fonts.
let withNanoGlyph = (svgIcon, _options) => svgIcon
