import {type Client} from '@atproto/lex'
import {type NsidString} from '@atproto/syntax'
import {type I18n} from '@lingui/core'
export function getServiceAuthToken(options: {
  client: Client
  dispatchUrl?: string | URL
  aud?: string
  lxm: NsidString
  exp?: number
}): Promise<string>
export const SERVICE_AUTH_TTL_SEC: number
export function serviceAuthExp(ttlSec?: number): number
export function getVideoUploadLimits(client: Client, i18n: I18n): Promise<void>
