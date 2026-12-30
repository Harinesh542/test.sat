const test = require("node:test");
const assert = require("node:assert/strict");
const { validateStationInput } = require("../src/utils/validateStation");

const validStation = {
  name: "City Center",
  address: "1 Main Street",
  lat: 12.9,
  lng: 77.6,
  connectors: [{ type: "CCS2", powerKw: 50, available: 2, total: 2 }],
  pricePerKwh: 18,
};

test("accepts valid station data", () => {
  assert.deepEqual(validateStationInput(validStation), []);
});

test("rejects out-of-range coordinates and invalid connector availability", () => {
  const errors = validateStationInput({
    ...validStation,
    lat: 95,
    connectors: [{ type: "CCS2", powerKw: 50, available: 3, total: 2 }],
  });

  assert.ok(errors.some((error) => error.includes("Latitude")));
  assert.ok(errors.some((error) => error.includes("slot counts")));
});

test("rejects a missing station object", () => {
  assert.deepEqual(validateStationInput(null), ["Request body must be a station object."]);
});

test("validates provided opening hours", () => {
  assert.deepEqual(
    validateStationInput({ ...validStation, openingHours: "Open 24 hours" }),
    [],
  );
  assert.ok(
    validateStationInput({ ...validStation, openingHours: " " }).some((error) =>
      error.includes("Opening hours"),
    ),
  );
});

test("validates station user notes", () => {
  assert.deepEqual(
    validateStationInput({ ...validStation, userNotes: ["Easy to find."] }),
    [],
  );
  assert.ok(
    validateStationInput({ ...validStation, userNotes: ["x".repeat(501)] }).some(
      (error) => error.includes("User notes"),
    ),
  );
});
