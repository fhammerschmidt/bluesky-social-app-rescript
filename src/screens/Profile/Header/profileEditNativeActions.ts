import {msg} from '@lingui/core/macro'
import {type useLingui} from '@lingui/react'

import {cleanError} from '#/lib/strings/errors'
import {logger} from '#/logger'
import {type ImageMeta} from '#/state/gallery'
import {type useProfileUpdateMutation} from '#/state/queries/profile'
import {type DialogControlProps} from '#/components/Dialog'
import * as Toast from '#/components/Toast'
import {type useAnalytics} from '#/analytics'
import {
  logProfileLinkChanges,
  type ProfileLink,
  type useSetOwnProfileLinksCache,
  type useWriteProfileLinks,
} from '#/features/profileLinks'
import {type app} from '#/lexicons'
import {PRONOUN_SUGGESTIONS} from './PronounsDialog'
import {describePronounsChange} from './pronounSuggestions'

// Keep native catches so arbitrary JS thrown values reach the original error
// handler unwrapped. Both image setters retain their distinct nullish guards.
export function selectProfileImage(
  kind: 'avatar' | 'banner',
  img: ImageMeta | null,
  setNew: (value: ImageMeta | null | undefined) => void,
  setUrl: (value: string | null | undefined) => void,
  setError: (value: string) => void,
) {
  setError('')
  if (img === null || (kind === 'banner' && !img)) {
    setNew(null)
    setUrl(null)
    return
  }
  try {
    setNew(img)
    setUrl(img.path)
  } catch (e) {
    setError(cleanError(e))
  }
}

type SaveArgs = {
  isSavingRef: React.RefObject<boolean>
  setIsSaving: (v: boolean) => void
  setImageError: (v: string) => void
  linksDirty: boolean
  editedLinks: ProfileLink[] | undefined
  storedLinks: ProfileLink[] | null | undefined
  writeProfileLinks: ReturnType<typeof useWriteProfileLinks>
  updateProfileMutation: ReturnType<
    typeof useProfileUpdateMutation
  >['mutateAsync']
  profile: app.bsky.actor.defs.ProfileViewDetailed
  displayName: string
  description: string
  pronouns: string
  initialPronouns: string
  newUserAvatar: ImageMeta | null | undefined
  newUserBanner: ImageMeta | null | undefined
  ax: ReturnType<typeof useAnalytics>
  setOwnProfileLinksCache: ReturnType<typeof useSetOwnProfileLinksCache>
  control: DialogControlProps
  onUpdate?: () => void
  l: ReturnType<typeof useLingui>['_']
  i18n: ReturnType<typeof useLingui>['i18n']
}

// One native async boundary, not a second promise/catch wrapper: preserve the
// original save transaction order and its rejection/settlement timing.
export async function saveProfile({
  isSavingRef,
  setIsSaving,
  setImageError,
  linksDirty,
  editedLinks,
  storedLinks,
  writeProfileLinks,
  updateProfileMutation,
  profile,
  displayName,
  description,
  pronouns,
  initialPronouns,
  newUserAvatar,
  newUserBanner,
  ax,
  setOwnProfileLinksCache,
  control,
  onUpdate,
  l,
  i18n,
}: SaveArgs) {
  if (isSavingRef.current) return
  isSavingRef.current = true
  setIsSaving(true)
  setImageError('')
  try {
    const nextLinks = linksDirty ? editedLinks : undefined
    // The profile can only point at link records that already exist.
    const written = nextLinks
      ? await writeProfileLinks(profile.did, nextLinks, storedLinks ?? [])
      : undefined
    await updateProfileMutation({
      profile,
      updates: {
        displayName: displayName.trimEnd(),
        description: description.trimEnd(),
        ...(pronouns !== initialPronouns && {pronouns: pronouns.trim()}),
        ...(written && {
          links: written.refs.length ? written.refs : undefined,
        }),
      },
      newUserAvatar,
      newUserBanner,
    })
    const pronounsChange = describePronounsChange(
      initialPronouns,
      pronouns,
      PRONOUN_SUGGESTIONS.map(s => i18n._(s)),
    )
    if (pronounsChange) {
      ax.metric('profile:pronouns:save', pronounsChange)
    }
    if (nextLinks && written) {
      logProfileLinkChanges(
        ax,
        storedLinks ?? [],
        nextLinks.map((link, i) => ({...link, uri: written.refs[i].uri})),
      )
      setOwnProfileLinksCache(profile.did, nextLinks, written.refs)
      await written.deleteRemoved()
    }
    control.close(() => onUpdate?.())
    Toast.show(l(msg({message: 'Profile updated', context: 'toast'})))
  } catch (e) {
    logger.error('Failed to update user profile', {message: String(e)})
    // Left set on success, so Save stays off while the dialog closes.
    isSavingRef.current = false
    setIsSaving(false)
  }
}
