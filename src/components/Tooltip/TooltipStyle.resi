type border = {color: option<string>, width: float}
type colors = {surface: string, text: string, border: border}
let bubbleMaxWidth: float
let arrowSize: float
let arrowHalfSize: float
let minEdgeSpace: float
let getTooltipStyle: (RescriptUi.theme, TooltipTypes.color) => colors
