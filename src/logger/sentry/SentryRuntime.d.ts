import {
  type addBreadcrumb,
  type captureException,
  type captureFeedback,
  type captureMessage,
  type featureFlagsIntegration,
  type getClient,
  type setUser,
  type startInactiveSpan,
  type withActiveSpan,
  type withScope,
  type wrap,
} from '@sentry/react-native'
export const Sentry: {
  addBreadcrumb: typeof addBreadcrumb
  captureException: typeof captureException
  captureFeedback: typeof captureFeedback
  captureMessage: typeof captureMessage
  featureFlagsIntegration: typeof featureFlagsIntegration
  getClient: typeof getClient
  setUser: typeof setUser
  startInactiveSpan: typeof startInactiveSpan
  withActiveSpan: typeof withActiveSpan
  withScope: typeof withScope
  wrap: typeof wrap
}
