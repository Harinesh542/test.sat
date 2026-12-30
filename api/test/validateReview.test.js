const test = require("node:test");
const assert = require("node:assert/strict");
const { normalizeReview } = require("../src/utils/validateReview");

test("normalizes a guest review", () => {
  const result = normalizeReview({
    author: " ",
    rating: 5,
    comment: "  Easy to use.  ",
  });

  assert.deepEqual(result.errors, []);
  assert.deepEqual(result.data, {
    author: "Guest",
    rating: 5,
    comment: "Easy to use.",
  });
});

test("rejects invalid rating and empty review", () => {
  const result = normalizeReview({ rating: 6, comment: " " });
  assert.equal(result.data, undefined);
  assert.equal(result.errors.length, 2);
});
