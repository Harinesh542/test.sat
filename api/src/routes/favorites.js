const express = require("express");
const mongoose = require("mongoose");
const requireAuth = require("../middleware/requireAuth").requireAuth;
const Station = require("../models/Station");
const User = require("../models/User");

const router = express.Router();

router.use(requireAuth);

router.get("/", async (request, response, next) => {
  try {
    const user = await User.findById(request.userId)
      .populate("favorites")
      .lean();
    if (!user) {
      return response.status(401).json({ error: "Account no longer exists." });
    }
    return response.json(user.favorites.filter(Boolean));
  } catch (error) {
    return next(error);
  }
});

router.get("/:stationId", async (request, response, next) => {
  if (!mongoose.isValidObjectId(request.params.stationId)) {
    return response.status(400).json({ error: "Invalid station ID." });
  }

  try {
    const user = await User.exists({
      _id: request.userId,
      favorites: request.params.stationId,
    });
    return response.json({ favorite: Boolean(user) });
  } catch (error) {
    return next(error);
  }
});

router.post("/:stationId", async (request, response, next) => {
  if (!mongoose.isValidObjectId(request.params.stationId)) {
    return response.status(400).json({ error: "Invalid station ID." });
  }

  try {
    const stationExists = await Station.exists({ _id: request.params.stationId });
    if (!stationExists) {
      return response.status(404).json({ error: "Station not found." });
    }

    const user = await User.findByIdAndUpdate(
      request.userId,
      { $addToSet: { favorites: request.params.stationId } },
      { new: true },
    );
    if (!user) {
      return response.status(401).json({ error: "Account no longer exists." });
    }
    return response.status(204).end();
  } catch (error) {
    return next(error);
  }
});

router.delete("/:stationId", async (request, response, next) => {
  if (!mongoose.isValidObjectId(request.params.stationId)) {
    return response.status(400).json({ error: "Invalid station ID." });
  }

  try {
    const user = await User.findByIdAndUpdate(
      request.userId,
      { $pull: { favorites: request.params.stationId } },
      { new: true },
    );
    if (!user) {
      return response.status(401).json({ error: "Account no longer exists." });
    }
    return response.status(204).end();
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
