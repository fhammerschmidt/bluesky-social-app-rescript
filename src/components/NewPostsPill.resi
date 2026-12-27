type author = Presentation.author
type variant = Presentation.variant

type props = {
  visible: bool,
  variant?: variant,
  count?: float,
  authors?: array<author>,
  showArrow?: bool,
  text?: string,
  label?: string,
  style?: NativeStyle.t,
  testID?: string,
  onPress: unit => unit,
}

let make: React.component<props>
let \"NewPostsPill": React.component<props>
