export function useFollowersPromoDismissed(): readonly [
  boolean,
  (dismissed: boolean | undefined) => void,
]
