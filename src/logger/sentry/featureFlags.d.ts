import {type featureFlagsIntegration as createIntegration} from '@sentry/react-native'
export const featureFlagsIntegration: ReturnType<typeof createIntegration>
export function recordFeatureFlagEvaluation(name: string, value: unknown): void
