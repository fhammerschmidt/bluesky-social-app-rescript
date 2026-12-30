// A native Error subclass, used as an instanceof discriminator by the composer.
export class ReplyDeletedError extends Error {
  constructor() {
    super('Could not resolve reply')
  }
}
