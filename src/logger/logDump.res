type entry = {
  id: string,
  timestamp: float,
  level: LoggerTypes.level,
  context: option<LoggerTypes.context>,
  message: LoggerTypes.message,
  metadata: LoggerTypes.metadata,
}

let entries: ref<array<entry>> = ref([])

let add = entry => {
  entries.contents->Array.unshift(entry)->ignore
  entries := entries.contents->Array.slice(~start=0, ~end=500)
}

let getEntries = () => entries.contents
