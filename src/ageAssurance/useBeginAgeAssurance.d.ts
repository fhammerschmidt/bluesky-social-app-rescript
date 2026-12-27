import {type UseMutationResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export function useBeginAgeAssurance(): UseMutationResult<
  void,
  Error,
  Omit<app.bsky.ageassurance.begin.$InputBody, 'countryCode' | 'regionCode'>
>
