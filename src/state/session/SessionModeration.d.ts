import type {Client} from '@atproto/lex'

import type {SessionAccount} from './types'
type ModerationSession = {appviewClient: Client; chatClient: Client}
export function saveLabelers(did: string, value: string[]): void
export function readLabelers(did: string): string[] | undefined
export function applyLabelersToClient(
  client: Client,
  subscribedDids: string[],
): void
export function configureModerationForGuest(): void
export function configureModerationForAccount(
  bundle: ModerationSession,
  account: SessionAccount,
): void
