import {type ImagePickerAsset} from 'expo-image-picker'
import {type Client} from '@atproto/lex'
import {type I18n, type MessageDescriptor} from '@lingui/core'

import {type AnalyticsContextType} from '#/analytics'
import {type RestoredVideo} from './drafts/state/DraftRestore'
import {type ComposerAction} from './state/composer'

// Temporary TypeScript boundary until ComposePost itself is migrated.
export function useSelectVideo(
  translate: (descriptor: MessageDescriptor) => string,
  i18n: I18n,
  pdsClient: Client,
  dispatchUrl: string,
  dispatch: (action: ComposerAction) => void,
  analytics: AnalyticsContextType,
): (postId: string, asset: ImagePickerAsset) => Promise<void>
export function useRestoreVideo(
  translate: (descriptor: MessageDescriptor) => string,
  i18n: I18n,
  pdsClient: Client,
  dispatchUrl: string,
  dispatch: (action: ComposerAction) => void,
  analytics: AnalyticsContextType,
): (postId: string, video: RestoredVideo) => Promise<void>
