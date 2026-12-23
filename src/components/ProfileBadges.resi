type size = [#xs | #sm | #md | #lg | #xl]

type props = {
  profile: Bindings.ProfileModeration.view,
  interactive?: bool,
  inline?: bool,
  size: size,
  style?: Bindings.NativeStyle.t,
  allowFontScaling?: bool,
}

let \"ProfileBadges": React.component<props>
let make: React.component<props>
