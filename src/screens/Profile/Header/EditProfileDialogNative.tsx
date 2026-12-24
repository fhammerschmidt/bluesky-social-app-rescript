import {useCallback, useEffect, useRef, useState} from 'react'
import {msg} from '@lingui/core/macro'
import {useLingui} from '@lingui/react'

import {MAX_DESCRIPTION, MAX_DISPLAY_NAME} from '#/lib/constants'
import {useCallOnce} from '#/lib/once'
import {cleanError} from '#/lib/strings/errors'
import {isOverMaxGraphemeCount} from '#/lib/strings/helpers'
import {logger} from '#/logger'
import {type ImageMeta} from '#/state/gallery'
import {useProfileUpdateMutation} from '#/state/queries/profile'
import {useTheme} from '#/alf'
import * as Dialog from '#/components/Dialog'
import * as Toast from '#/components/Toast'
import {useSimpleVerificationState} from '#/components/verification/verificationState'
import {useAnalytics} from '#/analytics'
import {
  logProfileLinkChanges,
  type ProfileLink,
  sameProfileLinks,
  useCanEditProfileLinks,
  useOwnProfileLinksQuery,
  useSetOwnProfileLinksCache,
  useWriteProfileLinks,
} from '#/features/profileLinks'
import {type app} from '#/lexicons'
import {
  cancelButton as renderCancelButton,
  render as renderEditProfile,
  saveButton as renderSaveButton,
} from './ProfileEditForm'
import {PRONOUN_SUGGESTIONS} from './PronounsDialog'
import {describePronounsChange} from './pronounSuggestions'

export function DialogInner({
  profile,
  onUpdate,
  setDirty,
  onPressCancel,
}: {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  onUpdate?: () => void
  setDirty: (dirty: boolean) => void
  onPressCancel: () => void
}) {
  const {_, i18n} = useLingui()
  const t = useTheme()
  const ax = useAnalytics()
  const control = Dialog.useDialogContext()
  // the dialog's contents mount on every open, so this fires once per open
  useCallOnce(() => {
    ax.metric('profile:edit:open', {})
  })()
  const verification = useSimpleVerificationState({
    profile,
  })
  const {
    mutateAsync: updateProfileMutation,
    error: updateProfileError,
    isError: isUpdateProfileError,
  } = useProfileUpdateMutation()
  /*
   * Covers the whole save, not just the profile mutation: links are written
   * first, and a second save started meanwhile would create every new link's
   * record again. The ref catches a second press before the re-render.
   */
  const [isSaving, setIsSaving] = useState(false)
  const isSavingRef = useRef(false)
  const [imageError, setImageError] = useState('')
  const initialDisplayName = profile.displayName || ''
  const [displayName, setDisplayName] = useState(initialDisplayName)
  const initialDescription = profile.description || ''
  const [description, setDescription] = useState(initialDescription)
  const initialPronouns = profile.pronouns || ''
  const [pronouns, setPronouns] = useState(initialPronouns)
  const pronounsControl = Dialog.useDialogControl()
  const [userBanner, setUserBanner] = useState<string | undefined | null>(
    profile.banner,
  )
  const [userAvatar, setUserAvatar] = useState<string | undefined | null>(
    profile.avatar,
  )
  const [newUserBanner, setNewUserBanner] = useState<
    ImageMeta | undefined | null
  >()
  const [newUserAvatar, setNewUserAvatar] = useState<
    ImageMeta | undefined | null
  >()

  const linksEnabled = useCanEditProfileLinks()
  const {data: storedLinks} = useOwnProfileLinksQuery(profile.did, {
    enabled: linksEnabled,
  })
  const writeProfileLinks = useWriteProfileLinks()
  const setOwnProfileLinksCache = useSetOwnProfileLinksCache()
  /*
   * Unset until the owner edits their links, so edits always start from the
   * loaded records and a save can't overwrite links that hadn't loaded yet.
   */
  const [editedLinks, setEditedLinks] = useState<ProfileLink[]>()
  const links = editedLinks ?? storedLinks
  const linksLoaded = !!storedLinks

  useEffect(() => {
    if (!linksEnabled || !storedLinks) return
    ax.metric('profile:links:editorOpen', {
      linkCount: storedLinks.length,
    })
    // Once, when the links first load.
    // oxlint-disable-next-line react-hooks/exhaustive-deps
  }, [linksEnabled, linksLoaded])
  const [isDraggingLinks, setIsDraggingLinks] = useState(false)
  // on Android the sheet turns its own drag off while scrolled, so put that back after
  const sheetDragWasDisabled = useRef(false)

  const profileDirty =
    displayName !== initialDisplayName ||
    description !== initialDescription ||
    pronouns !== initialPronouns ||
    userAvatar !== profile.avatar ||
    userBanner !== profile.banner
  const linksDirty =
    !!editedLinks &&
    !!storedLinks &&
    !sameProfileLinks(editedLinks, storedLinks)
  const dirty = profileDirty || linksDirty

  useEffect(() => {
    setDirty(dirty)
  }, [dirty, setDirty])

  const onSelectNewAvatar = useCallback(
    (img: ImageMeta | null) => {
      setImageError('')
      if (img === null) {
        setNewUserAvatar(null)
        setUserAvatar(null)
        return
      }
      try {
        setNewUserAvatar(img)
        setUserAvatar(img.path)
      } catch (e) {
        setImageError(cleanError(e))
      }
    },
    [setNewUserAvatar, setUserAvatar, setImageError],
  )

  const onSelectNewBanner = useCallback(
    (img: ImageMeta | null) => {
      setImageError('')
      if (!img) {
        setNewUserBanner(null)
        setUserBanner(null)
        return
      }
      try {
        setNewUserBanner(img)
        setUserBanner(img.path)
      } catch (e) {
        setImageError(cleanError(e))
      }
    },
    [setNewUserBanner, setUserBanner, setImageError],
  )

  const onPressSave = useCallback(async () => {
    if (isSavingRef.current) return
    isSavingRef.current = true
    setIsSaving(true)
    setImageError('')
    try {
      const nextLinks = linksDirty ? editedLinks : undefined
      // the profile can only point at link records that already exist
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
      Toast.show(_(msg({message: 'Profile updated', context: 'toast'})))
    } catch (e) {
      logger.error('Failed to update user profile', {message: String(e)})
      // left set on success, so Save stays off while the dialog closes
      isSavingRef.current = false
      setIsSaving(false)
    }
  }, [
    updateProfileMutation,
    profile,
    onUpdate,
    control,
    displayName,
    description,
    pronouns,
    initialPronouns,
    newUserAvatar,
    newUserBanner,
    setImageError,
    _,
    i18n,
    editedLinks,
    linksDirty,
    storedLinks,
    ax,
    writeProfileLinks,
    setOwnProfileLinksCache,
  ])

  const displayNameTooLong = isOverMaxGraphemeCount({
    text: displayName,
    maxCount: MAX_DISPLAY_NAME,
  })
  const descriptionTooLong = isOverMaxGraphemeCount({
    text: description,
    maxCount: MAX_DESCRIPTION,
  })

  const cancelButton = useCallback(
    () => renderCancelButton(_, onPressCancel),
    [onPressCancel, _],
  )
  const saveButton = useCallback(
    () =>
      renderSaveButton(
        _,
        t,
        dirty,
        onPressSave,
        isSaving,
        displayNameTooLong,
        descriptionTooLong,
      ),
    [
      _,
      t,
      dirty,
      onPressSave,
      isSaving,
      displayNameTooLong,
      descriptionTooLong,
    ],
  )
  return renderEditProfile({
    l: _,
    t,
    isDraggingLinks,
    cancelButton,
    saveButton,
    userBanner,
    onSelectNewBanner,
    userAvatar,
    onSelectNewAvatar,
    isUpdateProfileError,
    updateProfileError,
    imageError,
    displayNameTooLong,
    displayName,
    setDisplayName,
    showVerificationWarning:
      verification.isVerified &&
      verification.role === 'default' &&
      displayName !== initialDisplayName,
    descriptionTooLong,
    description,
    setDescription,
    pronouns,
    pronounsControl,
    setPronouns,
    linksEnabled,
    links,
    did: profile.did,
    setEditedLinks,
    onDragStateChange: dragging => {
      setIsDraggingLinks(dragging)
      if (dragging) {
        sheetDragWasDisabled.current = control.disableDrag
        control.setDisableDrag(true)
      } else {
        control.setDisableDrag(sheetDragWasDisabled.current)
      }
    },
  })
}
