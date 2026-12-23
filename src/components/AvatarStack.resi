type props = {
  profiles: array<Bindings.ProfileModeration.view>,
  size?: float,
  numPending?: float,
  backgroundColor?: string,
  borderWidth?: float,
  overlap?: float,
  lastOnTop?: bool,
}

type fetchProps = {profiles: array<string>, size?: float, backgroundColor?: string}
let \"AvatarStack": React.component<props>
let make: React.component<props>
let \"AvatarStackWithFetch": React.component<fetchProps>
