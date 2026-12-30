import {type FeatureDefinitions, type GrowthBook} from '@growthbook/growthbook'
import {type I18n} from '@lingui/core'

import {Features} from './features/FeatureKeys'
import {type Metadata} from './metadata'
export {Features}
export const features: GrowthBook
export const init: Promise<void>
export type FeatureFetchStrategy = 'prefer-low-latency' | 'prefer-fresh-gates'
export function refresh(options: {
  strategy: FeatureFetchStrategy
}): Promise<void>
export function getFeatures(): FeatureDefinitions
export function getFeatureDescription(
  feature: Features,
  i18n: I18n,
): {key: Features; name: string; description: string} | null
export function getTargetedFeatures(
  i18n: I18n,
): {key: Features; name: string; description: string}[]
export function isOnForBetaUser(feature: Features): boolean
export function setAttributes(metadata: Metadata): void
