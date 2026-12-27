import {
  type Agent,
  type AgentOptions,
  type Client,
  type ClientOptions,
} from '@atproto/lex'
type CreateLexClientOptions = ClientOptions & {
  includeDeviceSessionHeaders?: boolean
}
export function createLexClient(
  agent: Agent | AgentOptions,
  options?: CreateLexClientOptions,
): Client
export function createServiceClient(service: string): Client
