export class PermissionDeniedError extends Error {
  constructor() {
    super('Permission denied')
  }
}
export function isPermissionDenied(
  reason: unknown,
): reason is PermissionDeniedError {
  return reason instanceof PermissionDeniedError
}
