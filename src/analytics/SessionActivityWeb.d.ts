type Source =
  | 'mount'
  | 'return'
  | 'keydown'
  | 'pointerdown'
  | 'click'
  | 'beforeinput'
  | 'input'
  | 'scroll'
  | 'popstate'
export function recordSessionActivity(source: Source): void
export function observeSessionActivity(): () => void
export function useSessionActivity(): void
