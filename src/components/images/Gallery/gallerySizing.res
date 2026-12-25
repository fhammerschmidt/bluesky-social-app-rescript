let \"MIN_ASPECT_RATIO" = 2. / 3.
let \"MAX_ASPECT_RATIO" = 3. / 2.

// The original default argument handles undefined, not explicit null.
@get external width: Nullable.t<Post.aspectRatio> => float = "width"
@get external height: Nullable.t<Post.aspectRatio> => float = "height"

let getAspectRatio = ratio => {
  if typeof(ratio) == #undefined {
    None
  } else {
    let width = width(ratio)
    let height = height(ratio)
    if (
      Bindings.JsValue.isTruthy(width) &&
      width > 0. &&
      Bindings.JsValue.isTruthy(height) &&
      height > 0.
    ) {
      Some(width / height)
    } else {
      None
    }
  }
}

type heightProps = {
  isWithinChat: bool,
  isWithinQuote: option<bool>,
  gtPhone: bool,
  gtMobile: bool,
}

@get external isWithinChatValue: heightProps => bool = "isWithinChat"
@get external isWithinQuoteValue: heightProps => option<bool> = "isWithinQuote"
@get external gtPhoneValue: heightProps => bool = "gtPhone"
@get external gtMobileValue: heightProps => bool = "gtMobile"

let getContentHeight = props => {
  let isWithinChat = isWithinChatValue(props)
  let isWithinQuote = isWithinQuoteValue(props)
  let gtPhone = gtPhoneValue(props)
  let gtMobile = gtMobileValue(props)
  if isWithinChat {
    120.
  } else if Bindings.JsValue.isTruthy(isWithinQuote) {
    gtMobile ? 220. : gtPhone ? 190. : 150.
  } else {
    gtMobile ? 300. : gtPhone ? 260. : 200.
  }
}

type dimsInput = {height: float, aspectRatio: Nullable.t<float>}
type dims = {width: float, height: float, aspectRatio: float, isCropped: bool}
@get external inputHeight: dimsInput => float = "height"
@get external inputRatio: dimsInput => Nullable.t<float> = "aspectRatio"

let computeDims = props => {
  let height = inputHeight(props)
  let aspectRatio = inputRatio(props)
  let raw = aspectRatio->Nullable.toOption->Option.getOr(1.)
  let clamped = Math.max(\"MIN_ASPECT_RATIO", Math.min(raw, \"MAX_ASPECT_RATIO"))
  {width: Math.floor(height * clamped), height, aspectRatio: clamped, isCropped: raw !== clamped}
}
