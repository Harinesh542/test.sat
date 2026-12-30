const test = require("node:test");
const assert = require("node:assert/strict");
const bcrypt = require("bcryptjs");
const app = require("../src/app");
const Station = require("../src/models/Station");
const User = require("../src/models/User");

async function withServer(run) {
  const server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  const address = server.address();
  try {
    await run(`http://127.0.0.1:${address.port}`);
  } finally {
    await new Promise((resolve, reject) => {
      server.close((error) => (error ? reject(error) : resolve()));
    });
  }
}

test("registration and login validate credentials and issue a token", async () => {
  const originalFindOne = User.findOne;
  const originalCreate = User.create;
  const originalSecret = process.env.JWT_SECRET;
  const users = [];
  process.env.JWT_SECRET = "test-jwt-secret-that-is-at-least-32-characters-long";
  User.findOne = (filter) => {
    const email =
      filter.email ?? filter.$or?.find((item) => item.email)?.email;
    const phone =
      filter.phone ?? filter.$or?.find((item) => item.phone)?.phone;
    const user = users.find(
      (item) =>
        (email && item.email === email) || (phone && item.phone === phone),
    );
    return {
      lean: async () => (user ? { _id: user._id } : null),
      select: async () => user ?? null,
    };
  };
  User.create = async (input) => {
    const user = {
      ...input,
      _id: `user-${users.length + 1}`,
      id: `user-${users.length + 1}`,
    };
    users.push(user);
    return user;
  };

  try {
    await withServer(async (baseUrl) => {
      const invalid = await fetch(`${baseUrl}/api/auth/register`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: "bad", password: "short" }),
      });
      assert.equal(invalid.status, 400);

      const registration = await fetch(`${baseUrl}/api/auth/register`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: "Test Driver",
          email: "DRIVER@example.com",
          phone: "+1 (415) 555-2671",
          password: "charge-safe-123",
        }),
      });
      assert.equal(registration.status, 201);
      const registered = await registration.json();
      assert.equal(registered.user.email, "driver@example.com");
      assert.equal(typeof registered.token, "string");
      assert.equal("passwordHash" in registered.user, false);
      assert.notEqual(users[0].passwordHash, "charge-safe-123");
      assert.equal(
        await bcrypt.compare("charge-safe-123", users[0].passwordHash),
        true,
      );

      const duplicate = await fetch(`${baseUrl}/api/auth/register`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: "Test Driver",
          email: "driver@example.com",
          phone: "+1 (415) 555-2671",
          password: "charge-safe-123",
        }),
      });
      assert.equal(duplicate.status, 409);

      const login = await fetch(`${baseUrl}/api/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          identifier: "DRIVER@example.com",
          password: "charge-safe-123",
        }),
      });
      assert.equal(login.status, 200);
      assert.equal(typeof (await login.json()).token, "string");

      const phoneLogin = await fetch(`${baseUrl}/api/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          identifier: "+1 (415) 555-2671",
          password: "charge-safe-123",
        }),
      });
      assert.equal(phoneLogin.status, 200);
      assert.equal(typeof (await phoneLogin.json()).token, "string");

      const wrongPassword = await fetch(`${baseUrl}/api/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          identifier: "driver@example.com",
          password: "wrong-password",
        }),
      });
      assert.equal(wrongPassword.status, 401);
    });
  } finally {
    User.findOne = originalFindOne;
    User.create = originalCreate;
    if (originalSecret === undefined) delete process.env.JWT_SECRET;
    else process.env.JWT_SECRET = originalSecret;
  }
});

test("station endpoints create, list, edit, and delete stations", async () => {
  const originals = {
    find: Station.find,
    create: Station.create,
    exists: Station.exists,
    findById: Station.findById,
    findByIdAndDelete: Station.findByIdAndDelete,
    findByIdAndUpdate: Station.findByIdAndUpdate,
  };
  const stations = [];
  let nextId = 0;
  Station.find = () => ({
    sort: () => ({ lean: async () => stations }),
  });
  Station.create = async (input) => {
    const station = { ...input, _id: `station-${++nextId}` };
    stations.push(station);
    return station;
  };
  Station.exists = async (filter) =>
    stations.some((station) => station._id === filter._id);
  Station.findByIdAndUpdate = async (id, update) => {
    const station = stations.find((item) => item._id === id);
    if (!station) return null;
    if (update.$push?.reviews) {
      station.reviews ??= [];
      station.reviews.push({
        ...update.$push.reviews,
        id: "review-1",
        createdAt: new Date(),
      });
    }
    return station;
  };
  Station.findById = async (id) => {
    const station = stations.find((item) => item._id === id);
    if (!station) return null;
    return {
      ...station,
      toObject: () => ({ ...station }),
      save: async function save() {
        Object.assign(station, this);
      },
    };
  };
  Station.findByIdAndDelete = async (id) => {
    const index = stations.findIndex((station) => station._id === id);
    if (index < 0) return null;
    return stations.splice(index, 1)[0];
  };

  try {
    await withServer(async (baseUrl) => {
      const stationInput = {
        name: "Central Charge",
        address: "1 Main Road, Bengaluru",
        lat: 12.9,
        lng: 77.6,
        connectors: [{ type: "CCS2", powerKw: 50, available: 2, total: 2 }],
        pricePerKwh: 18,
        openingHours: "Open 24 hours",
      };
      const create = await fetch(`${baseUrl}/api/stations`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(stationInput),
      });
      assert.equal(create.status, 201);
      const created = await create.json();

      const list = await fetch(`${baseUrl}/api/stations`);
      assert.equal((await list.json()).length, 1);

      const edit = await fetch(`${baseUrl}/api/stations/${created._id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name: "Updated Charge" }),
      });
      assert.equal(edit.status, 200);
      assert.equal((await edit.json()).name, "Updated Charge");

      const invalidEdit = await fetch(`${baseUrl}/api/stations/${created._id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name: "" }),
      });
      assert.equal(invalidEdit.status, 400);

      const review = await fetch(
        `${baseUrl}/api/stations/${created._id}/reviews`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            author: "Guest Driver",
            rating: 5,
            comment: "Easy to find.",
          }),
        },
      );
      assert.equal(review.status, 201);
      assert.equal((await review.json()).review.author, "Guest Driver");
      assert.equal(stations[0].reviews[0].comment, "Easy to find.");

      const remove = await fetch(`${baseUrl}/api/stations/${created._id}`, {
        method: "DELETE",
      });
      assert.equal(remove.status, 204);
      assert.equal(stations.length, 0);
    });
  } finally {
    Station.find = originals.find;
    Station.create = originals.create;
    Station.exists = originals.exists;
    Station.findById = originals.findById;
    Station.findByIdAndDelete = originals.findByIdAndDelete;
    Station.findByIdAndUpdate = originals.findByIdAndUpdate;
  }
});

test("favorite endpoints require login and save stations to the user account", async () => {
  const originals = {
    userFindById: User.findById,
    userFindByIdAndUpdate: User.findByIdAndUpdate,
    userExists: User.exists,
    stationExists: Station.exists,
  };
  const secret = process.env.JWT_SECRET;
  process.env.JWT_SECRET = "test-jwt-secret-that-is-at-least-32-characters-long";
  const userId = "64c13ab08edf48a008793cac";
  const stationId = "64c13ab08edf48a008793cad";
  const user = { _id: userId, favorites: [] };
  const station = {
    _id: stationId,
    name: "Central Charge",
    address: "1 Main Road, Bengaluru",
  };

  User.findById = () => ({
    populate: () => ({
      lean: async () => ({ ...user, favorites: user.favorites.map(() => station) }),
    }),
  });
  User.findByIdAndUpdate = async (_id, update) => {
    if (update.$addToSet && !user.favorites.includes(update.$addToSet.favorites)) {
      user.favorites.push(update.$addToSet.favorites);
    }
    if (update.$pull) {
      user.favorites = user.favorites.filter(
        (favorite) => favorite !== update.$pull.favorites,
      );
    }
    return user;
  };
  User.exists = async (filter) => user.favorites.includes(filter.favorites);
  Station.exists = async (filter) => filter._id === stationId;

  try {
    const { createAccessToken } = require("../src/utils/tokens");
    const token = createAccessToken(userId);
    await withServer(async (baseUrl) => {
      const unauthorized = await fetch(`${baseUrl}/api/favorites`);
      assert.equal(unauthorized.status, 401);

      const add = await fetch(`${baseUrl}/api/favorites/${stationId}`, {
        method: "POST",
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal(add.status, 204);

      const status = await fetch(`${baseUrl}/api/favorites/${stationId}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.deepEqual(await status.json(), { favorite: true });

      const list = await fetch(`${baseUrl}/api/favorites`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal((await list.json())[0].name, "Central Charge");

      const remove = await fetch(`${baseUrl}/api/favorites/${stationId}`, {
        method: "DELETE",
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal(remove.status, 204);
      assert.deepEqual(user.favorites, []);

      const invalidId = await fetch(`${baseUrl}/api/favorites/not-an-id`, {
        method: "POST",
        headers: { Authorization: `Bearer ${token}` },
      });
      assert.equal(invalidId.status, 400);
    });
  } finally {
    User.findById = originals.userFindById;
    User.findByIdAndUpdate = originals.userFindByIdAndUpdate;
    User.exists = originals.userExists;
    Station.exists = originals.stationExists;
    if (secret === undefined) delete process.env.JWT_SECRET;
    else process.env.JWT_SECRET = secret;
  }
});
