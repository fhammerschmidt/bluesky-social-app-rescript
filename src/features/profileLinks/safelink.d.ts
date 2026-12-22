export function checkSafelink(
  url: string,
): Promise<'block' | 'warn' | 'whitelist' | 'none'>
