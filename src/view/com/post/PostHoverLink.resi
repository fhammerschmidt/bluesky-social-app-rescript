type kind = Feed({testID: string, feedContext: Nullable.t<string>}) | Standalone

type props = {
  kind: kind,
  style: NativeStyle.t,
  href: string,
  onBeforePress: unit => unit,
  children: array<React.element>,
  ref?: ReactRef.t<NativeView.node>,
}

let make: React.component<props>
