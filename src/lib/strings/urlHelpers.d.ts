// Temporary TypeScript boundary until the remaining callers move to ReScript.
import {type AtUriString} from '@atproto/syntax'
import type * as tldts from 'tldts'

export const bskyAppHost: 'https://bsky.app'
export const bskyHostingEndswith: '.host.bsky.network'
export const chatInviteCodeRegex: RegExp
export function canParseUrl(url: string | URL, base?: string | URL): boolean
export function isValidDomain(str: string): boolean
export function makeRecordUri(
  didOrName: string,
  collection: string,
  rkey: string,
): AtUriString
export function toNiceDomain(url: string): string
export function toShortUrl(url: string): string
export function toShareUrl(url: string): string
export function toBskyAppUrl(url: string): string
export function toNiceHostingUrl(url: string): string
export function isBlueskyHostedUrl(url: string): boolean
export function isBskyAppUrl(url: string): boolean
export function isRelativeUrl(url: string): boolean
export function isBskyRSSUrl(url: string): boolean
export function isExternalUrl(url: string): boolean
export function isTrustedUrl(url: string): boolean
export function isBskyPostUrl(url: string): boolean
export function isBskyCustomFeedUrl(url: string): boolean
export function isBskyListUrl(url: string): boolean
export function isBskyStartUrl(url: string): boolean
export function isBskyStarterPackUrl(url: string): boolean
export function getChatInviteCodeFromUrl(url: string): string | undefined
export function isBskyChatInviteUrl(url: string): boolean
export function isBskyDownloadUrl(url: string): boolean
export function convertBskyAppUrlIfNeeded(url: string): string
export function listUriToHref(url: string): string
export function feedUriToHref(url: string): string
export function parsePostAtUri(
  uri: string | null | undefined,
): string | undefined
export function postUriToRelativePath(
  uri: string,
  options?: {handle?: string},
): string | undefined
export function linkRequiresWarning(uri: string, label: string): boolean
export function labelToDomain(label: string): string | undefined
export function isPossiblyAUrl(str: string): boolean
export function splitApexDomain(
  hostname: string,
  dynamicTldts: typeof tldts,
): [string, string]
export function createBskyAppAbsoluteUrl(path: string): string
export function createProxiedUrl(url: string): string
export function isShortLink(url: string): boolean
export function shortLinkToHref(url: string): string
export function getHostnameFromUrl(url: string | URL): string | null
export function getServiceAuthAudFromUrl(url: string | URL): string | null
export function definitelyUrl(maybeUrl: string): string | null
