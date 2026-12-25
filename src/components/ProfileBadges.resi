type size = [#xs | #sm | #md | #lg | #xl]

type props = {
  profile: ProfileModeration.view,
  interactive?: bool,
  inline?: bool,
  size: size,
  style?: NativeStyle.t,
  allowFontScaling?: bool,
}

let \"ProfileBadges": React.component<props>
let make: React.component<props>
