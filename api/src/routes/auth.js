const bcrypt = require("bcryptjs");
const express = require("express");
const User = require("../models/User");
const { normalizeRegistration } = require("../utils/validateRegistration");
const { createAccessToken } = require("../utils/tokens");

const router = express.Router();

router.post("/register", async (request, response, next) => {
  const { errors, data } = normalizeRegistration(request.body);
  if (errors.length) {
    return response.status(400).json({ error: errors.join(" ") });
  }

  try {
    const existingUser = await User.findOne({
      $or: [{ email: data.email }, { phone: data.phone }],
    }).lean();
    if (existingUser) {
      return response
        .status(409)
        .json({ error: "An account with that email or phone already exists." });
    }

    const passwordHash = await bcrypt.hash(data.password, 12);
    const user = await User.create({
      name: data.name,
      email: data.email,
      phone: data.phone,
      passwordHash,
    });

    return response.status(201).json({
      message: "Account created.",
      token: createAccessToken(user.id),
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
      },
    });
  } catch (error) {
    if (error.code === 11000) {
      return response
        .status(409)
        .json({ error: "An account with that email or phone already exists." });
    }
    return next(error);
  }
});

router.post("/login", async (request, response, next) => {
  const email =
    typeof request.body?.email === "string"
      ? request.body.email.trim().toLowerCase()
      : "";
  const password =
    typeof request.body?.password === "string" ? request.body.password : "";

  if (!email || !password) {
    return response.status(400).json({ error: "Email and password are required." });
  }

  try {
    const user = await User.findOne({ email }).select("+passwordHash");
    if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
      return response.status(401).json({ error: "Email or password is incorrect." });
    }

    return response.json({
      token: createAccessToken(user.id),
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
      },
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
