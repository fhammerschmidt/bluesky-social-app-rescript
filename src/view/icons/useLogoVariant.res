@unboxed
type logoVariant = | @as("default") Default | @as("kawaii") Kawaii

let useLogoVariant = allowVariants => {
  let kawaii = Kawaii.useKawaiiMode()->Option.getOr(false)
  if allowVariants->Option.getOr(true) && kawaii {
    Kawaii
  } else {
    Default
  }
}
