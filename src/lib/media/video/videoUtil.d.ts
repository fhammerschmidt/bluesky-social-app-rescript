import {type Client} from '@atproto/lex'

import {type SupportedMimeTypes} from '#/lib/constants'
export function createVideoEndpointUrl(
  route: string,
  params?: Record<string, string>,
): string
export function createVideoServiceClient(token: string): Client
export function createTokenlessVideoServiceClient(): Client
export function mimeToExt(
  mimeType: SupportedMimeTypes | (string & {}),
): 'mp4' | 'webm' | 'mpeg' | 'mov' | 'gif'
export function extToMime(
  ext: string,
): 'video/mp4' | 'video/webm' | 'video/mpeg' | 'video/quicktime' | 'image/gif'
