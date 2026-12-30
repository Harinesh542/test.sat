const test = require("node:test");
const assert = require("node:assert/strict");
const { normalizeRegistration } = require("../src/utils/validateRegistration");

const validInput = {
  name: "A Driver",
  email: "Driver@Example.com",
  phone: "+1 (415) 555-2671",
  password: "charge-safe-123",
};

test("normalizes valid registration fields", () => {
  const result = normalizeRegistration(validInput);

  assert.deepEqual(result.errors, []);
  assert.equal(result.data.name, "A Driver");
  assert.equal(result.data.email, "driver@example.com");
  assert.equal(result.data.phone, "+14155552671");
  assert.equal(result.data.password, validInput.password);
});

test("rejects invalid email, phone, and weak password", () => {
  const result = normalizeRegistration({
    ...validInput,
    email: "not-an-email",
    phone: "123",
    password: "short",
  });

  assert.equal(result.data, undefined);
  assert.equal(result.errors.length, 3);
});

test("rejects passwords over bcrypt's 72-byte limit", () => {
  const result = normalizeRegistration({
    ...validInput,
    password: "a".repeat(73),
  });

  assert.ok(result.errors.some((error) => error.includes("72 bytes")));
});
