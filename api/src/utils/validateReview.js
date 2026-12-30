function normalizeReview(input) {
  if (!input || typeof input !== "object" || Array.isArray(input)) {
    return { errors: ["Review must be an object."] };
  }

  const author =
    typeof input.author === "string" && input.author.trim()
      ? input.author.trim()
      : "Guest";
  const comment = typeof input.comment === "string" ? input.comment.trim() : "";
  const rating = input.rating;
  const errors = [];

  if (author.length > 80) {
    errors.push("Name must be 80 characters or fewer.");
  }
  if (!Number.isInteger(rating) || rating < 1 || rating > 5) {
    errors.push("Rating must be a whole number from 1 to 5.");
  }
  if (!comment || comment.length > 1000) {
    errors.push("Review must be between 1 and 1000 characters.");
  }

  return {
    errors,
    data: errors.length ? undefined : { author, rating, comment },
  };
}

module.exports = { normalizeReview };
