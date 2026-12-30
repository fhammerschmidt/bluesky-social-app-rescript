// The card's web body renders RichText and avatars that can themselves
// contain hover targets. Keep the recursive runtime component edge without
// a cyclic ReScript module dependency.
type props = {
  children: React.element,
  did: string,
  disable?: bool,
  inline?: bool,
  style?: NativeStyle.t,
}

@module("#/components/ProfileHoverCard")
external make: React.component<props> = "ProfileHoverCard"
