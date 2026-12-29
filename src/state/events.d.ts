type UnlistenFn = () => void
export function emitSoftReset(): void
export function listenSoftReset(fn: () => void): UnlistenFn
export function emitPushNotificationOpened(): void
export function listenPushNotificationOpened(fn: () => void): UnlistenFn
export function emitSessionDropped(): void
export function listenSessionDropped(fn: () => void): UnlistenFn
export function emitNetworkConfirmed(): void
export function listenNetworkConfirmed(fn: () => void): UnlistenFn
export function emitNetworkLost(): void
export function listenNetworkLost(fn: () => void): UnlistenFn
export function emitPostCreated(): void
export function listenPostCreated(fn: () => void): UnlistenFn
export function emitFocusSearch(): void
export function listenFocusSearch(fn: () => void): UnlistenFn
