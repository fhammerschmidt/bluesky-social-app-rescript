export type ActionedSubject =
  import('#/lexicons').tools.ozone.inbox.listActionedSubjects.$OutputBody['subjects'][number]
export function useActionedSubjectLabels(
  item: Pick<
    ActionedSubject,
    'src' | 'subject' | 'enforcement' | 'latestAction'
  >,
): {subject: string; summary: string | undefined} | undefined
