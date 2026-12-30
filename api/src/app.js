const cors = require("cors");
const express = require("express");
const authRouter = require("./routes/auth");
const favoritesRouter = require("./routes/favorites");
const stationsRouter = require("./routes/stations");

const app = express();

app.use(
  cors({
    origin: process.env.ADMIN_ORIGIN || "http://localhost:5173",
  }),
);
app.use(express.json({ limit: "100kb" }));

app.get("/health", (_request, response) => {
  response.json({ status: "ok" });
});

app.use("/api/auth", authRouter);
app.use("/api/favorites", favoritesRouter);
app.use("/api/stations", stationsRouter);

app.use((request, response) => {
  response.status(404).json({ error: `Route not found: ${request.method} ${request.path}` });
});

app.use((error, _request, response, _next) => {
  if (error.type === "entity.parse.failed") {
    return response.status(400).json({ error: "Request body must contain valid JSON." });
  }

  if (error.name === "ValidationError" || error.name === "CastError") {
    return response.status(400).json({ error: error.message });
  }

  console.error(error);
  return response.status(500).json({ error: "An unexpected server error occurred." });
});

module.exports = app;
