export type SessionRecord = {id: string; lastEventAt?: number}
export function readSessionRecord(): SessionRecord | undefined
export function getSessionId(): string
