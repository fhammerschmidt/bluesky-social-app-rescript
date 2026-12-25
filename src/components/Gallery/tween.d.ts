export function tween(
  start: number,
  end: number,
  duration: number,
): (cb: (value: number) => void, done?: () => void) => () => void
