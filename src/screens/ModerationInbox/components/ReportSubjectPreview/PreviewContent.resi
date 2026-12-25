type route = {screen: string, params?: dict<unknown>}
@unboxed type linkTarget = Path(string) | Route(route)

type props = {
  testID: string,
  title: string,
  leading?: React.element,
  children?: React.element,
  metadataText?: array<string>,
  loading?: bool,
  moderation: Nullable.t<Bindings.ProfileModeration.ui>,
  to?: linkTarget,
  openLabel?: string,
  openTestID?: string,
}

let \"PreviewContent": React.component<props>
let make: React.component<props>
