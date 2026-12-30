const stationStatuses = ["open", "closed", "maintenance"];

function validateStationInput(input) {
  const errors = [];

  if (!input || typeof input !== "object" || Array.isArray(input)) {
    return ["Request body must be a station object."];
  }

  if (typeof input.name !== "string" || !input.name.trim()) {
    errors.push("Name is required.");
  }
  if (typeof input.address !== "string" || !input.address.trim()) {
    errors.push("Address is required.");
  }
  if (typeof input.lat !== "number" || input.lat < -90 || input.lat > 90) {
    errors.push("Latitude must be a number between -90 and 90.");
  }
  if (typeof input.lng !== "number" || input.lng < -180 || input.lng > 180) {
    errors.push("Longitude must be a number between -180 and 180.");
  }
  if (typeof input.pricePerKwh !== "number" || input.pricePerKwh < 0) {
    errors.push("Price per kWh must be a non-negative number.");
  }
  if (
    input.openingHours !== undefined &&
    (typeof input.openingHours !== "string" ||
      !input.openingHours.trim() ||
      input.openingHours.length > 100)
  ) {
    errors.push("Opening hours must be non-empty and at most 100 characters.");
  }
  if (input.status !== undefined && !stationStatuses.includes(input.status)) {
    errors.push("Status must be open, closed, or maintenance.");
  }
  if (!Array.isArray(input.connectors) || input.connectors.length === 0) {
    errors.push("At least one connector is required.");
  } else {
    input.connectors.forEach((connector, index) => {
      if (
        !connector ||
        typeof connector.type !== "string" ||
        !connector.type.trim() ||
        typeof connector.powerKw !== "number" ||
        connector.powerKw < 1 ||
        !Number.isInteger(connector.available) ||
        !Number.isInteger(connector.total) ||
        connector.total < 1 ||
        connector.available < 0 ||
        connector.available > connector.total
      ) {
        errors.push(`Connector ${index + 1} has invalid type, power, or slot counts.`);
      }
    });
  }
  if (
    input.amenities !== undefined &&
    (!Array.isArray(input.amenities) ||
      input.amenities.some((amenity) => typeof amenity !== "string"))
  ) {
    errors.push("Amenities must be an array of strings.");
  }
  if (
    input.userNotes !== undefined &&
    (!Array.isArray(input.userNotes) ||
      input.userNotes.some(
        (note) => typeof note !== "string" || note.length > 500,
      ))
  ) {
    errors.push("User notes must be an array of strings up to 500 characters.");
  }

  return errors;
}

module.exports = { validateStationInput };
