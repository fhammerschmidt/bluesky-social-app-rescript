export function useFullscreen(
  ref?: React.RefObject<HTMLElement | null>,
): readonly [boolean, () => void]
