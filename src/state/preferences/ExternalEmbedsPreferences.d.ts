import {type ReactNode} from 'react'

import {type EmbedPlayerSource} from '#/lib/strings/embedPlayer'
import {type Schema} from '#/state/persisted/PersistedStore'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useExternalEmbedsPrefs(): Schema['externalEmbeds']
export function useSetExternalEmbedPref(): (
  source: EmbedPlayerSource,
  value: 'show' | 'hide' | undefined,
) => void
