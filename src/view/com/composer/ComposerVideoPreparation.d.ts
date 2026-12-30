import {type ImagePickerAsset} from 'expo-image-picker'
import {type Client} from '@atproto/lex'
import {type I18n} from '@lingui/core'

import {type AnalyticsContextType} from '#/analytics'
import {type RestoredVideo} from './drafts/state/DraftRestore'
import {type ComposerAction} from './state/composer'

export function needsProbe(asset: ImagePickerAsset): boolean
export function mergeProbe(
  asset: ImagePickerAsset,
  probed: ImagePickerAsset,
): ImagePickerAsset
export function startSelected(
  asset: ImagePickerAsset,
  postId: string,
  ax: AnalyticsContextType,
  dispatch: (action: ComposerAction) => void,
  pdsClient: Client,
  dispatchUrl: string,
  i18n: I18n,
): void
export function startRestored(
  asset: ImagePickerAsset,
  postId: string,
  videoInfo: RestoredVideo,
  ax: AnalyticsContextType,
  dispatch: (action: ComposerAction) => void,
  pdsClient: Client,
  dispatchUrl: string,
  i18n: I18n,
): void
