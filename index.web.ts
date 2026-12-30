import '#/platform/markBundleStartTime'
import '#/platform/polyfills'

import {registerRootComponent} from 'expo'

// Initialize Sentry and load the stylesheet before evaluating App.
import '#/logger/sentry/SentrySetup'
import './src/style.css'
import App from '#/App'

registerRootComponent(App)
