/**
 * React Native Web sets dir="auto" on root Text elements, so the browser
 * handles direction detection without JavaScript.
 */
let isRTLText = _text => false
