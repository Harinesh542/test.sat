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
  const identifier =
    typeof request.body?.identifier === "string"
      ? request.body.identifier.trim()
      : typeof request.body?.email === "string"
        ? request.body.email.trim()
        : "";
  const password =
    typeof request.body?.password === "string" ? request.body.password : "";

  if (!identifier || !password) {
    return response
      .status(400)
      .json({ error: "Email or phone number and password are required." });
  }

  try {
    const accountFilter = identifier.includes("@")
      ? { email: identifier.toLowerCase() }
      : { phone: `+${identifier.replace(/\D/g, "")}` };
    const user = await User.findOne(accountFilter).select("+passwordHash");
    if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
      return response
        .status(401)
        .json({ error: "Email/phone number or password is incorrect." });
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
