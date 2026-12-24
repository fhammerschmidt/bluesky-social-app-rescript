import {type BlobRef} from '@atproto/lex'
import {AtUri, type DidString} from '@atproto/syntax'
import {useQuery} from '@tanstack/react-query'

import {uploadBlob} from '#/lib/api'
import {LINK_FAVICON_PROXY} from '#/lib/constants'
import {blobToDataUri} from '#/lib/media/mediaUtil'
import {isNetworkError} from '#/lib/strings/errors'
import {isRecordNotFoundError} from '#/lib/xrpc-error'
import {logger} from '#/logger'
import {STALE} from '#/state/queries'
import {usePdsClient} from '#/state/session'
import {app} from '#/lexicons'
import {
  ownProfileLinksQueryKey,
  type StrongRef,
  useWriteProfileLinksCore,
} from './profileLinksState'
import {type ProfileLink} from './profileLinkTypes'
import {linksFromRecords} from './record'

export {
  useCanEditProfileLinks,
  useProfileViewLinks,
  useSetOwnProfileLinksCache,
} from './profileLinksState'

/**
 * The owner's links read from their own repo, for editing. Profile views only
 * carry icon URLs, and saving a link back needs its icon blob.
 */
export function useOwnProfileLinksQuery(did: DidString, {enabled = true} = {}) {
  const pdsClient = usePdsClient()
  return useQuery({
    queryKey: ownProfileLinksQueryKey(did),
    enabled,
    staleTime: STALE.MINUTES.ONE,
    queryFn: async (): Promise<ProfileLink[]> => {
      let refs: StrongRef[] | undefined
      try {
        const res = await pdsClient.get(app.bsky.actor.profile, {repo: did})
        refs = res.value.links
      } catch (e) {
        if (isRecordNotFoundError(e)) return []
        throw e
      }
      const records = await Promise.all(
        (refs ?? []).map(async ref => {
          try {
            const res = await pdsClient.get(app.bsky.actor.link, {
              repo: did,
              rkey: new AtUri(ref.uri).rkey,
            })
            return {uri: res.uri, cid: res.cid as string, value: res.value}
          } catch (e) {
            // the profile can point at a record that was since deleted
            if (isRecordNotFoundError(e)) return undefined
            throw e
          }
        }),
      )
      return linksFromRecords(
        refs,
        records.filter(record => record !== undefined),
      )
    },
  })
}

// Retain the native catch until arbitrary JS rejection identity is available
// through the compiler's exception boundary. The ReScript core creates this
// cleanup after writing records, without inserting a Promise hop.
export function useWriteProfileLinks() {
  return useWriteProfileLinksCore((pdsClient, did, removed) => async () => {
    try {
      await Promise.all(
        removed.map(link =>
          pdsClient.delete(app.bsky.actor.link, {
            repo: did,
            rkey: new AtUri(link.uri!).rkey,
          }),
        ),
      )
    } catch (e) {
      if (!isNetworkError(e)) {
        logger.error('Failed to delete profile link records', {
          safeMessage: e,
        })
      }
    }
  })
}

const FAVICON_TIMEOUT = 8e3

/**
 * Fetches a site's favicon through cardyb and uploads it to the user's PDS,
 * like a link card thumbnail. Storing the blob on the record means it's
 * scanned like any other profile image, instead of hotlinked. Resolves to
 * undefined when the site has no usable icon; the pill falls back to a globe.
 *
 * Also resolves to a data URI of the icon: the CDN can't serve the blob until
 * the profile is saved and a record points at it, so the editor shows this
 * instead.
 *
 * Always asks for the site's current icon, skipping cardyb's and the HTTP
 * cache, so re-adding a link picks up a favicon the site has since changed.
 */
export function useUploadLinkIcon() {
  const pdsClient = usePdsClient()
  return async (
    url: string,
  ): Promise<{icon: BlobRef; previewUrl: string} | undefined> => {
    const controller = new AbortController()
    const timeout = setTimeout(() => controller.abort(), FAVICON_TIMEOUT)
    let icon: Blob
    try {
      const res = await fetch(
        `${LINK_FAVICON_PROXY()}${encodeURIComponent(url)}&fresh=true`,
        {signal: controller.signal, cache: 'no-store'},
      )
      if (!res.ok || res.headers.get('content-type') !== 'image/png') {
        return undefined
      }
      icon = await res.blob()
    } catch {
      // no icon is a normal outcome, e.g. a slow site
      return undefined
    } finally {
      clearTimeout(timeout)
    }
    try {
      const [{blob}, previewUrl] = await Promise.all([
        uploadBlob(pdsClient, icon, 'image/png'),
        blobToDataUri(icon),
      ])
      return {icon: blob, previewUrl}
    } catch (e) {
      if (!isNetworkError(e)) {
        logger.error('Failed to upload profile link icon', {safeMessage: e})
      }
      return undefined
    }
  }
}
