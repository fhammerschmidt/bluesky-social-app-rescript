import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {type PostInteractionSettingsFormProps} from './PostInteractionForm'

export type {PostInteractionSettingsFormProps} from './PostInteractionForm'
export {make as PostInteractionSettingsForm} from './PostInteractionForm'
export {usePrefetchPostInteractionSettings} from './PostInteractionPrefetch'

export type PostInteractionSettingsDialogProps = {
  control: DialogControlProps
  /**
   * URI of the post to edit the interaction settings for. Could be a root post
   * or could be a reply.
   */
  postUri: string
  /**
   * The URI of the root post in the thread. Used to determine if the viewer
   * owns the threadgate record and can therefore edit it.
   */
  rootPostUri: string
  /**
   * Optional initial {@link app.bsky.feed.defs.ThreadgateView} to use if we
   * happen to have one before opening the settings dialog.
   */
  initialThreadgateView?: app.bsky.feed.defs.ThreadgateView
}

/** Threadgate settings dialog. Used in the composer. */
export function PostInteractionSettingsControlledDialog(
  props: PostInteractionSettingsFormProps & {control: DialogControlProps},
): ReactElement

/** Threadgate settings dialog. Used in the thread. */
export function PostInteractionSettingsDialog(
  props: PostInteractionSettingsDialogProps,
): ReactElement

export function PostInteractionSettingsDialogControlledInner(
  props: PostInteractionSettingsDialogProps,
): ReactElement
