import {type Agent, type Client} from '@atproto/lex'
import {type PasswordSession} from '@atproto/lex-password-session'
export {NotAuthenticatedError} from './NotAuthenticatedError'
export function buildAppviewClient(agent: Agent): Client
export function buildPdsClient(agent: Agent): Client
export function buildChatClient(agent: Agent): Client
export function buildFirstPartyProxyClient(agent: Agent): Client
export function buildThirdPartyProxyClient(agent: Agent): Client
export function routeSessionToPds(
  session: PasswordSession,
  pdsUrl: string,
): Agent
export function getUnauthenticatedThrowingClient(): Client
export function getPublicAppviewClient(): Client
