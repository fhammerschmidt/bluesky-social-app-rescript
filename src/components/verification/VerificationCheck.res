// Forward the complete open native SVG props, minus the local discriminator.
let \"VerificationCheck" = React.component((props: dict<unknown>) => {
  let verifier =
    props->Dict.get("verifier")->Option.map(Bindings.JsValue.isTruthy)->Option.getOr(false)
  let rest = dict{...props}
  rest->Dict.delete("verifier")
  verifier
    ? React.jsx(SvgIconVerifierCheck.\"VerifierCheck", rest)
    : React.jsx(SvgIconVerifiedCheck.\"VerifiedCheck", rest)
})

let make = \"VerificationCheck"
