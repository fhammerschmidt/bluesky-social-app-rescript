import {
  type AbortUploadResponse,
  type FinishUploadResponse,
  type StartUploadResponse,
  type UploadStatusResponse,
} from './types'
export class MultipartUploadError extends Error {
  constructor(message: string, error?: string, status?: number)
  error?: string
  status?: number
}
export function startUpload(options: {
  token: string
  video: {size: number; mimeType: string}
  name: string
  signal: AbortSignal
}): Promise<StartUploadResponse>
export function finishUpload(
  jobId: string,
  token: string,
  signal: AbortSignal,
): Promise<FinishUploadResponse>
export function getUploadStatus(
  jobId: string,
  token: string,
  signal?: AbortSignal,
): Promise<UploadStatusResponse>
export function abortUpload(
  jobId: string,
  token: string,
  signal?: AbortSignal,
): Promise<AbortUploadResponse>
export function completedStatus(
  status: UploadStatusResponse,
): FinishUploadResponse | undefined
