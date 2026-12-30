const mongoose = require("mongoose");

const connectorSchema = new mongoose.Schema(
  {
    type: { type: String, required: true, trim: true },
    powerKw: { type: Number, required: true, min: 1 },
    available: { type: Number, required: true, min: 0 },
    total: { type: Number, required: true, min: 1 },
  },
  { _id: false },
);

const reviewSchema = new mongoose.Schema(
  {
    author: { type: String, required: true, trim: true, maxlength: 80 },
    rating: { type: Number, required: true, min: 1, max: 5 },
    comment: { type: String, required: true, trim: true, maxlength: 1000 },
  },
  { timestamps: true },
);

const stationSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true, maxlength: 120 },
    address: { type: String, required: true, trim: true, maxlength: 300 },
    lat: { type: Number, required: true, min: -90, max: 90 },
    lng: { type: Number, required: true, min: -180, max: 180 },
    connectors: {
      type: [connectorSchema],
      required: true,
      validate: {
        validator: (connectors) => connectors.length > 0,
        message: "At least one connector is required.",
      },
    },
    pricePerKwh: { type: Number, required: true, min: 0 },
    openingHours: {
      type: String,
      trim: true,
      maxlength: 100,
      default: "Hours not provided",
    },
    status: {
      type: String,
      enum: ["open", "closed", "maintenance"],
      default: "open",
    },
    amenities: [{ type: String, trim: true }],
    userNotes: [{ type: String, trim: true, maxlength: 500 }],
    reviews: [reviewSchema],
  },
  { timestamps: true },
);

module.exports = mongoose.model("Station", stationSchema);
