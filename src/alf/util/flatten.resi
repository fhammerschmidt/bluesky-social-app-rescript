let flatten: NativeStyle.t => dict<unknown>
let flattenToCSS: NativeStyle.t => JsxDOMStyle.t
type padding = {paddingTop: float, paddingBottom: float, paddingLeft: float, paddingRight: float}
let extractPadding: NativeStyle.t => padding
