const jwt = require("jsonwebtoken");

function requireAuth(request, response, next) {
  const authorization = request.get("authorization") || "";
  const token = authorization.startsWith("Bearer ")
    ? authorization.slice("Bearer ".length)
    : "";

  if (!token) {
    return response.status(401).json({ error: "Sign in to access favorites." });
  }

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    if (typeof payload === "string" || typeof payload.sub !== "string") {
      return response.status(401).json({ error: "Invalid access token." });
    }
    request.userId = payload.sub;
    return next();
  } catch {
    return response.status(401).json({ error: "Invalid or expired access token." });
  }
}

module.exports = { requireAuth };
