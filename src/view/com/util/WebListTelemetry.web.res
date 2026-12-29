type analytics
@module("#/analytics") external useAnalytics: unit => analytics = "useAnalytics"

type diagnostics = {
  renderedRowCount: int,
  contentHeight: float,
  sessionAgeMs: float,
  heapUsedBytes?: float,
  heapLimitBytes?: float,
}

type sizeFields = {itemCount: int, milestone: int}
type sizeMetric = {...sizeFields, ...diagnostics}

type taskFields = {
  itemCount: int,
  taskCount: int,
  totalDurationMs: float,
  maxDurationMs: float,
  intervalMs: float,
}

type taskMetric = {...taskFields, ...diagnostics}
@val @scope("Object") external sizePayload: (sizeFields, diagnostics) => sizeMetric = "assign"
@val @scope("Object") external taskPayload: (taskFields, diagnostics) => taskMetric = "assign"
@send external reportSize: (analytics, @as("web:list:size") _, sizeMetric) => unit = "metric"
@send external reportTasks: (analytics, @as("web:list:longTasks") _, taskMetric) => unit = "metric"

let milestones = [100, 250, 500, 1000]
let reportInterval = 60000.0

type props = {
  containerRef: React.ref<Nullable.t<Dom.element>>,
  enabled: bool,
  itemCount: int,
  rowNodesRef: React.ref<Map.t<int, Dom.element>>,
}

type stats = {mutable taskCount: int, mutable totalDurationMs: float, mutable maxDurationMs: float}

let diagnostics = (
  startedAt,
  containerRef: React.ref<Nullable.t<Dom.element>>,
  rowNodesRef: React.ref<Map.t<int, Dom.element>>,
): diagnostics => {
  let renderedRowCount = rowNodesRef.current->Map.size
  let contentHeight = switch containerRef.current {
  | Nullable.Value(node) => node->BrowserGeometry.scrollHeight
  | _ => 0.0
  }
  let sessionAgeMs = Date.now() - startedAt
  switch BrowserPerformance.memory {
  | Nullable.Value(memory) => {
      renderedRowCount,
      contentHeight,
      sessionAgeMs,
      heapUsedBytes: memory.usedJSHeapSize,
      heapLimitBytes: memory.jsHeapSizeLimit,
    }
  | _ => {renderedRowCount, contentHeight, sessionAgeMs}
  }
}

/** APP-2859 sampled diagnostic telemetry correlates list growth and main-thread stalls without row content. */
let create = (~startedAt, ~sampled) =>
  ({containerRef, enabled, itemCount, rowNodesRef}: props) => {
    let analytics = useAnalytics()
    let reportedMilestones = React.useRef(Set.make())
    let itemCountRef = React.useRef(itemCount)
    React.useEffect1(() => {
      itemCountRef.current = itemCount
      None
    }, [itemCount])
    let isLargeList = itemCount >= 100
    React.useEffect5(() => {
      if sampled && enabled {
        for milestone of Array.asIterable(milestones) {
          if itemCount >= milestone && !(reportedMilestones.current->Set.has(milestone)) {
            reportedMilestones.current->Set.add(milestone)
            analytics->reportSize(
              sizePayload(
                {itemCount, milestone},
                diagnostics(startedAt, containerRef, rowNodesRef),
              ),
            )
          }
        }
      }
      None
    }, (analytics, containerRef, enabled, itemCount, rowNodesRef))
    React.useEffect5(() => {
      if !sampled || !enabled || !isLargeList || !BrowserPerformance.supportsObserver() {
        None
      } else {
        let stats = {taskCount: 0, totalDurationMs: 0.0, maxDurationMs: 0.0}
        let observer = BrowserPerformance.makeObserver(list => {
          for entry of Array.asIterable(list->BrowserPerformance.entries) {
            stats.taskCount = stats.taskCount + 1
            stats.totalDurationMs = stats.totalDurationMs + entry.duration
            stats.maxDurationMs = Math.max(stats.maxDurationMs, entry.duration)
          }
        })
        let observing = try {
          observer->BrowserPerformance.observe({kind: #longtask})
          true
        } catch {
        | _ => false
        }
        if !observing {
          None
        } else {
          let report = () => {
            if stats.taskCount !== 0 {
              analytics->reportTasks(
                taskPayload(
                  {
                    itemCount: itemCountRef.current,
                    taskCount: stats.taskCount,
                    totalDurationMs: Math.round(stats.totalDurationMs),
                    maxDurationMs: Math.round(stats.maxDurationMs),
                    intervalMs: reportInterval,
                  },
                  diagnostics(startedAt, containerRef, rowNodesRef),
                ),
              )
              stats.taskCount = 0
              stats.totalDurationMs = 0.0
              stats.maxDurationMs = 0.0
            }
          }
          let interval = Timer.setInterval(report, reportInterval)
          Some(
            () => {
              Timer.clearInterval(interval)
              observer->BrowserPerformance.disconnect
              report()
            },
          )
        }
      }
    }, (analytics, containerRef, enabled, isLargeList, rowNodesRef))
  }
