// Affine 3x3 transformation matrix. Mutate its nine cells in place so the
// gesture worklets don't allocate a replacement matrix on every frame.
type matrix = array<float>
type position = {x: float, y: float}

let createTransform = @directive("'worklet'") (): matrix => [1., 0., 0., 0., 1., 0., 0., 0., 1.]

let applyRounding =
  @directive("'worklet'") (t: matrix) => {
    t->Array.setUnsafe(2, Math.round(t->Array.getUnsafe(2)))
    t->Array.setUnsafe(5, Math.round(t->Array.getUnsafe(5)))
    // 0.985, 0.99, 0.995, then 1.
    t->Array.setUnsafe(0, Math.round(t->Array.getUnsafe(0) * 200.) / 200.)
    t->Array.setUnsafe(4, Math.round(t->Array.getUnsafe(0) * 200.) / 200.)
  }

// The pager only uses translation and uniform scaling: no skew or rotation.
let readTransform =
  @directive("'worklet'") (t: matrix) => {
    let scale = t->Array.getUnsafe(0)
    let translateX = t->Array.getUnsafe(2)
    let translateY = t->Array.getUnsafe(5)
    (translateX, translateY, scale)
  }

let prependTranslate =
  @directive("'worklet'") (t: matrix, x, y) => {
    t->Array.setUnsafe(
      2,
      t->Array.getUnsafe(2) + (t->Array.getUnsafe(0) * x + t->Array.getUnsafe(1) * y),
    )
    t->Array.setUnsafe(
      5,
      t->Array.getUnsafe(5) + (t->Array.getUnsafe(3) * x + t->Array.getUnsafe(4) * y),
    )
  }

let prependScale =
  @directive("'worklet'") (t: matrix, value) => {
    t->Array.setUnsafe(0, t->Array.getUnsafe(0) * value)
    t->Array.setUnsafe(1, t->Array.getUnsafe(1) * value)
    t->Array.setUnsafe(3, t->Array.getUnsafe(3) * value)
    t->Array.setUnsafe(4, t->Array.getUnsafe(4) * value)
  }

let prependTransform =
  @directive("'worklet'") (ta: matrix, tb: matrix) => {
    // Read every left operand before writing any result, including when both
    // arguments happen to denote the same mutable matrix.
    let a00 = ta->Array.getUnsafe(0)
    let a01 = ta->Array.getUnsafe(1)
    let a02 = ta->Array.getUnsafe(2)
    let a10 = ta->Array.getUnsafe(3)
    let a11 = ta->Array.getUnsafe(4)
    let a12 = ta->Array.getUnsafe(5)
    let a20 = ta->Array.getUnsafe(6)
    let a21 = ta->Array.getUnsafe(7)
    let a22 = ta->Array.getUnsafe(8)
    ta->Array.setUnsafe(
      0,
      a00 * tb->Array.getUnsafe(0) + a01 * tb->Array.getUnsafe(3) + a02 * tb->Array.getUnsafe(6),
    )
    ta->Array.setUnsafe(
      1,
      a00 * tb->Array.getUnsafe(1) + a01 * tb->Array.getUnsafe(4) + a02 * tb->Array.getUnsafe(7),
    )
    ta->Array.setUnsafe(
      2,
      a00 * tb->Array.getUnsafe(2) + a01 * tb->Array.getUnsafe(5) + a02 * tb->Array.getUnsafe(8),
    )
    ta->Array.setUnsafe(
      3,
      a10 * tb->Array.getUnsafe(0) + a11 * tb->Array.getUnsafe(3) + a12 * tb->Array.getUnsafe(6),
    )
    ta->Array.setUnsafe(
      4,
      a10 * tb->Array.getUnsafe(1) + a11 * tb->Array.getUnsafe(4) + a12 * tb->Array.getUnsafe(7),
    )
    ta->Array.setUnsafe(
      5,
      a10 * tb->Array.getUnsafe(2) + a11 * tb->Array.getUnsafe(5) + a12 * tb->Array.getUnsafe(8),
    )
    ta->Array.setUnsafe(
      6,
      a20 * tb->Array.getUnsafe(0) + a21 * tb->Array.getUnsafe(3) + a22 * tb->Array.getUnsafe(6),
    )
    ta->Array.setUnsafe(
      7,
      a20 * tb->Array.getUnsafe(1) + a21 * tb->Array.getUnsafe(4) + a22 * tb->Array.getUnsafe(7),
    )
    ta->Array.setUnsafe(
      8,
      a20 * tb->Array.getUnsafe(2) + a21 * tb->Array.getUnsafe(5) + a22 * tb->Array.getUnsafe(8),
    )
  }

let prependPan =
  @directive("'worklet'") (t, translation: position) =>
    prependTranslate(t, translation.x, translation.y)

let prependPinch =
  @directive("'worklet'") (t, scale, origin: position, translation: position) => {
    prependTranslate(t, translation.x, translation.y)
    prependTranslate(t, origin.x, origin.y)
    prependScale(t, scale)
    prependTranslate(t, -origin.x, -origin.y)
  }
