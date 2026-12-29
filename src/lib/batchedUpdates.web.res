type reactDom = {unstable_batchedUpdates: (unit => unit) => unit}
@module("react-dom") external reactDom: reactDom = "default"
// Keep the original ReactDOM function identity, not an eta-expanded wrapper.
let batchedUpdates = reactDom.unstable_batchedUpdates
