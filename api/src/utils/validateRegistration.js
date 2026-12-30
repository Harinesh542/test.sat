function normalizeRegistration(input) {
  const errors = [];

  if (!input || typeof input !== "object" || Array.isArray(input)) {
    return { errors: ["Request body must be an object."] };
  }

  const name = typeof input.name === "string" ? input.name.trim() : "";
  const email =
    typeof input.email === "string" ? input.email.trim().toLowerCase() : "";
  const phoneDigits =
    typeof input.phone === "string" ? input.phone.replace(/\D/g, "") : "";
  const phone = phoneDigits ? `+${phoneDigits}` : "";
  const password = typeof input.password === "string" ? input.password : "";

  if (name.length < 2 || name.length > 100) {
    errors.push("Name must be between 2 and 100 characters.");
  }
  if (
    email.length > 254 ||
    !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)
  ) {
    errors.push("Enter a valid email address.");
  }
  if (phoneDigits.length < 8 || phoneDigits.length > 15) {
    errors.push("Enter a valid phone number with 8 to 15 digits.");
  }
  if (password.length < 8 || Buffer.byteLength(password, "utf8") > 72) {
    errors.push("Password must be at least 8 characters and at most 72 bytes.");
  }

  return {
    errors,
    data: errors.length ? undefined : { name, email, phone, password },
  };
}

module.exports = { normalizeRegistration };
