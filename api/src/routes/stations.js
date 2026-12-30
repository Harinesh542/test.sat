const express = require("express");
const Station = require("../models/Station");
const { validateStationInput } = require("../utils/validateStation");
const { normalizeReview } = require("../utils/validateReview");

const router = express.Router();

router.get("/", async (request, response, next) => {
  try {
    const { search, connector, available } = request.query;
    const filter = {};

    if (typeof search === "string" && search.trim()) {
      const escaped = search.trim().replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
      filter.$or = [
        { name: { $regex: escaped, $options: "i" } },
        { address: { $regex: escaped, $options: "i" } },
      ];
    }

    if (typeof connector === "string" && connector.trim()) {
      filter.connectors = { $elemMatch: { type: connector.trim() } };
    }

    if (available === "true") {
      filter.status = "open";
      filter.connectors = {
        ...(filter.connectors || {}),
        $elemMatch: {
          ...(filter.connectors?.$elemMatch || {}),
          available: { $gt: 0 },
        },
      };
    }

    const stations = await Station.find(filter).sort({ name: 1 }).lean();
    response.json(stations);
  } catch (error) {
    next(error);
  }
});

router.post("/", async (request, response, next) => {
  try {
    const errors = validateStationInput(request.body);
    if (errors.length) {
      return response.status(400).json({ error: errors.join(" ") });
    }

    const station = await Station.create(request.body);
    return response.status(201).json(station);
  } catch (error) {
    return next(error);
  }
});

router.patch("/:id", async (request, response, next) => {
  try {
    if (
      !request.body ||
      typeof request.body !== "object" ||
      Array.isArray(request.body)
    ) {
      return response.status(400).json({ error: "Request body must be an object." });
    }

    const allowedFields = [
      "name",
      "address",
      "lat",
      "lng",
      "connectors",
      "pricePerKwh",
      "openingHours",
      "status",
      "amenities",
      "userNotes",
    ];
    const updates = Object.fromEntries(
      Object.entries(request.body).filter(([key]) => allowedFields.includes(key)),
    );
    if (
      Object.keys(updates).length === 0 ||
      Object.keys(updates).length !== Object.keys(request.body).length
    ) {
      return response.status(400).json({ error: "No valid station fields to update." });
    }

    const station = await Station.findById(request.params.id);
    if (!station) {
      return response.status(404).json({ error: "Station not found." });
    }

    const current = station.toObject();
    const errors = validateStationInput({ ...current, ...updates });
    if (errors.length) {
      return response.status(400).json({ error: errors.join(" ") });
    }

    Object.assign(station, updates);
    await station.save();
    return response.json(station);
  } catch (error) {
    return next(error);
  }
});

router.delete("/:id", async (request, response, next) => {
  try {
    const station = await Station.findByIdAndDelete(request.params.id);
    if (!station) {
      return response.status(404).json({ error: "Station not found." });
    }
    return response.status(204).end();
  } catch (error) {
    return next(error);
  }
});

router.post("/:id/reviews", async (request, response, next) => {
  const { errors, data } = normalizeReview(request.body);
  if (errors.length) {
    return response.status(400).json({ error: errors.join(" ") });
  }

  try {
    const stationExists = await Station.exists({ _id: request.params.id });
    if (!stationExists) {
      return response.status(404).json({ error: "Station not found." });
    }
    const station = await Station.findByIdAndUpdate(
      request.params.id,
      { $push: { reviews: data } },
      { new: true, runValidators: true },
    );
    if (!station) {
      return response.status(404).json({ error: "Station not found." });
    }

    const review = station.reviews[station.reviews.length - 1];
    return response.status(201).json({
      review: {
        id: review.id,
        author: review.author,
        rating: review.rating,
        comment: review.comment,
        createdAt: review.createdAt,
      },
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
