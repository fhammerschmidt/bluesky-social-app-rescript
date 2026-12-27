import {type Context} from 'react'
import {type Client} from '@atproto/lex'

import {type PublicSessionBundle, type SessionBundle} from './SessionCore'
import {type SessionApiContext, type SessionStateContext} from './types'
export const stateContext: Context<SessionStateContext>
export const bundleContext: Context<SessionBundle | PublicSessionBundle | null>
export const apiContext: Context<SessionApiContext>
export const isCurrentSessionClientContext: Context<(client: Client) => boolean>
export function useOneTaskAtATime(): () => AbortSignal
export function useSession(): SessionStateContext
export function useSessionApi(): SessionApiContext
export function useRequireAuth(): (fn: () => unknown) => void
export function useIsCurrentSessionClient(): (client: Client) => boolean
export function useAppviewClient(): Client
export function usePdsClient(): Client
export function useChatClient(): Client
export function useFirstPartyProxyClient(): Client
export function useThirdPartyProxyClient(): Client
export function useLabelerProxyClient(labelerDid: string | undefined): Client
export function useMaybePdsClient(): Client | null
export function useMaybeChatClient(): Client | null
export function usePublicAppviewClient(): Client
