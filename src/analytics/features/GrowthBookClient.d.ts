import {
  type FeatureApiResponse,
  type GrowthBook,
  type Options,
  type RefreshFeaturesOptions,
} from '@growthbook/growthbook'
export function createGrowthBook(
  options: Options,
  fallback?: FeatureApiResponse,
): GrowthBook
export function refreshGrowthBook(
  client: GrowthBook,
  options?: RefreshFeaturesOptions,
): Promise<void>
