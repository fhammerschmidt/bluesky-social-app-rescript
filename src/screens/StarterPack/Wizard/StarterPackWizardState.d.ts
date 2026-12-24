import {type ReactNode} from 'react'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export type WizardStep = 'Details' | 'Profiles' | 'Feeds'
export type WizardAction =
  | {type: 'Next'}
  | {type: 'Back'}
  | {type: 'SetCanNext'; canNext: boolean}
  | {type: 'SetName'; name: string}
  | {type: 'SetDescription'; description: string}
  | {type: 'AddProfile'; profile: bsky.profile.AnyProfileView}
  | {type: 'RemoveProfile'; profileDid: string}
  | {type: 'AddFeed'; feed: app.bsky.feed.defs.GeneratorView}
  | {type: 'RemoveFeed'; feedUri: string}
  | {type: 'SetProcessing'; processing: boolean}
  | {type: 'SetError'; error: string}
export interface WizardState {
  canNext: boolean
  currentStep: WizardStep
  name?: string
  description?: string
  profiles: bsky.profile.AnyProfileView[]
  profileLimit: number
  feeds: app.bsky.feed.defs.GeneratorView[]
  processing: boolean
  error?: string
  transitionDirection: 'Backward' | 'Forward'
  targetDid?: string
}
export function useWizardState(): [WizardState, (action: WizardAction) => void]
export function Provider(props: {
  starterPack?: app.bsky.graph.defs.StarterPackView
  listItems?: app.bsky.graph.defs.ListItemView[]
  targetProfile: bsky.profile.AnyProfileView
  children: ReactNode
}): ReactNode
