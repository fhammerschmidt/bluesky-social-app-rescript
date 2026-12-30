import {type UseMutationResult} from '@tanstack/react-query'
export function useManageEmail2FA(): UseMutationResult<
  void,
  Error,
  {enabled: true; token?: undefined} | {enabled: false; token: string}
>
