type options = {query: string}
@module("react-responsive") external useMediaQuery: options => bool = "useMediaQuery"

type widthOptions = {minWidth?: float, maxWidth?: float}
@module("react-responsive") external useMediaQueryWidth: widthOptions => bool = "useMediaQuery"

type heightOptions = {minHeight: float}
@module("react-responsive") external useMediaQueryHeight: heightOptions => bool = "useMediaQuery"
