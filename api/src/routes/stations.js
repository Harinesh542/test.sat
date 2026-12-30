const express = require("express");
const Station = require("../models/Station");
const { validateStationInput } = require("../utils/validateStation");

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
    const { status } = request.body;
    if (!["open", "closed", "maintenance"].includes(status)) {
      return response.status(400).json({
        error: "Status must be open, closed, or maintenance.",
      });
    }

    const station = await Station.findByIdAndUpdate(
      request.params.id,
      { status },
      { new: true, runValidators: true },
    );
    if (!station) {
      return response.status(404).json({ error: "Station not found." });
    }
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

module.exports = router;
