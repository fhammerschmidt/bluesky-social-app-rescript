import {type UploadPartFn} from './types'
export function createUploadPart(
  jobId: string,
  getToken: (forceRefresh?: boolean) => Promise<string>,
): UploadPartFn
