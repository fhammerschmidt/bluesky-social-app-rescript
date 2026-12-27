type handle
@send external play: handle => unit = "play"

type props = {
  fill: string,
  width?: float,
  playOnMount?: bool,
  ref?: ReactRef.t<handle>,
}

@module("#/components/anim/AnimatedCheck") external make: React.component<props> = "AnimatedCheck"
