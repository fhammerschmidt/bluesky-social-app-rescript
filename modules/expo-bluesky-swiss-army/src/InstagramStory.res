// Construct the existing Error at its call site to retain the development caller diagnostic.
@module("./NotImplemented") @new
external unsupportedWithParams: 'a => JsError.t = "NotImplementedError"

let isAvailable = () => Promise.resolve(false)

let share = (options: SwissArmyTypes.instagramStoryOptions) =>
  Bindings.JsPromise.rejectError(unsupportedWithParams({"options": options}))
