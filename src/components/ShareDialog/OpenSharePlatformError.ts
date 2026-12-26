import {type OpenSharePlatformStep} from './types'

/** Why opening a platform's app failed, and at which step. */
export class OpenSharePlatformError extends Error {
  step: OpenSharePlatformStep

  constructor(step: OpenSharePlatformStep, message: string) {
    super(message)
    this.name = 'OpenSharePlatformError'
    this.step = step
  }
}
