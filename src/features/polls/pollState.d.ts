import {type PollTheme} from '#/features/polls/pollThemes'
export const pollMinOptions: 2
export const pollMaxOptions: 6
export const pollOptionMaxGraphemes: 25
export const minute: number
export const hour: number
export const day: number
export const pollDurations: number[]
export const pollDefaultDuration: number
export type PollEnd = {duration: number} | {endsAt: string}
export type PollOptionDraft = {id: string; text: string}
export type PollDraft = {
  options: PollOptionDraft[]
  end: PollEnd
  theme: PollTheme
}
export function createPollDraft(): PollDraft
export function addPollOption(poll: PollDraft): PollDraft
export function removePollOption(poll: PollDraft, id: string): PollDraft
export function updatePollOption(
  poll: PollDraft,
  id: string,
  text: string,
): PollDraft
export function reorderPollOptions(poll: PollDraft, ids: string[]): PollDraft
export function hasVisibleText(text: string): boolean
export function hasPollContent(poll: PollDraft): boolean
export function isPollValid(poll: PollDraft): boolean
export function hasPollEndPassed(end: PollEnd, now?: number): boolean
