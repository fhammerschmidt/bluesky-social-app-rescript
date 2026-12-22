/**
 * Returns a function that runs at most `concurrency` tasks at once. Tasks
 * started while every slot is busy wait their turn, in the order they were
 * started.
 */
export function createLimit(
  concurrency: number,
): <T>(task: () => Promise<T>) => Promise<T>
