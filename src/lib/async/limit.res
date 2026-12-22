/**
 * Returns a function that runs at most `concurrency` tasks at once. Tasks
 * started while every slot is busy wait their turn, in the order they were
 * started.
 */
let createLimit = concurrency => {
  let active = ref(0.0)
  let waiting = []
  async task => {
    if active.contents < concurrency {
      active := active.contents +. 1.0
    } else {
      // A finishing task hands its slot directly to the waiting task.
      await Promise.make((resolve, _) => waiting->Array.push(resolve))
    }
    try {
      await task()
    } finally {
      switch waiting->Array.shift {
      | Some(next) => next()
      | None => active := active.contents -. 1.0
      }
    }
  }
}
