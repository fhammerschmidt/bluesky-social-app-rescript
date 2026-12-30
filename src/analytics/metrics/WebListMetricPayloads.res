type milestone =
  | @as(100) Hundred | @as(250) TwoHundredFifty | @as(500) FiveHundred | @as(1000) Thousand

type webListSize = {
  itemCount: int,
  renderedRowCount: int,
  contentHeight: float,
  sessionAgeMs: float,
  milestone: milestone,
  heapUsedBytes?: float,
  heapLimitBytes?: float,
}

type webListLongTasks = {
  itemCount: int,
  renderedRowCount: int,
  taskCount: int,
  totalDurationMs: float,
  maxDurationMs: float,
  intervalMs: float,
  sessionAgeMs: float,
  heapUsedBytes?: float,
  heapLimitBytes?: float,
}
