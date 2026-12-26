/** Native JavaScript Error subclasses retained for the composer's instanceof checks. */
export class PostChangedError extends Error {
  constructor() {
    super('Post changed since the edit started')
  }
}

/**
 * The PDS saved the edit, but the AppView didn't show it in time. It may just
 * be slow, or it may have rejected the edit: it only accepts one edit, within
 * the edit window, that changes nothing but the text, facets, langs and alt
 * text, and adds self-labels without removing any.
 */
export class EditNotConfirmedError extends Error {
  constructor() {
    super('The AppView did not show the edit in time')
  }
}
