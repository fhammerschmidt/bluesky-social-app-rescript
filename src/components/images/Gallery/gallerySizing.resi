let \"MIN_ASPECT_RATIO": float
let \"MAX_ASPECT_RATIO": float
let getAspectRatio: Nullable.t<Post.aspectRatio> => option<float>

type heightProps = {
  isWithinChat: bool,
  isWithinQuote: option<bool>,
  gtPhone: bool,
  gtMobile: bool,
}

let getContentHeight: heightProps => float
type dimsInput = {height: float, aspectRatio: Nullable.t<float>}
type dims = {width: float, height: float, aspectRatio: float, isCropped: bool}
let computeDims: dimsInput => dims
