let decideShouldRoll = (isSet, count) =>
  if !isSet && count == 1.0 {
    true
  } else if count > 1.0 && count < 1000.0 {
    true
  } else if count > 0.0 {
    let remainder = Float.mod(count, 100.0)
    (isSet && remainder == 0.0) || (!isSet && remainder == 99.0)
  } else {
    false
  }
