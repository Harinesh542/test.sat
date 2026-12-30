import { useCallback, useEffect, useMemo, useState } from "react";

const apiBase = (import.meta.env.VITE_API_URL || "http://localhost:4000/api").replace(
  /\/$/,
  "",
);

async function apiRequest(path, options = {}) {
  const response = await fetch(`${apiBase}${path}`, {
    ...options,
    headers: {
      ...(options.body ? { "Content-Type": "application/json" } : {}),
      ...options.headers,
    },
  });

  if (response.status === 204) return null;
  const result = await response.json();
  if (!response.ok) {
    throw new Error(result.error || `Request failed (${response.status}).`);
  }
  return result;
}

const initialForm = {
  name: "",
  address: "",
  openingHours: "",
  userNotes: "",
  lat: "12.9716",
  lng: "77.5946",
  type: "CCS2",
  powerKw: "50",
  total: "2",
  pricePerKwh: "18",
};

function App() {
  const [stations, setStations] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [form, setForm] = useState(initialForm);
  const [saving, setSaving] = useState(false);
  const [editingStation, setEditingStation] = useState(null);

  const loadStations = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      setStations(await apiRequest("/stations"));
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadStations();
  }, [loadStations]);

  const totals = useMemo(
    () => ({
      count: stations.length,
      open: stations.filter((station) => station.status === "open").length,
      plugs: stations.reduce(
        (sum, station) =>
          sum + station.connectors.reduce((total, connector) => total + connector.total, 0),
        0,
      ),
      available: stations.reduce(
        (sum, station) =>
          sum +
          station.connectors.reduce(
            (total, connector) => total + connector.available,
            0,
          ),
        0,
      ),
    }),
    [stations],
  );

  function updateForm(event) {
    setForm((current) => ({ ...current, [event.target.name]: event.target.value }));
  }

  function startEditing(station) {
    const connector = station.connectors[0];
    setEditingStation(station);
    setForm({
      name: station.name,
      address: station.address,
      openingHours: station.openingHours || "Hours not provided",
      userNotes: (station.userNotes || []).join("\n"),
      lat: String(station.lat),
      lng: String(station.lng),
      type: connector.type,
      powerKw: String(connector.powerKw),
      total: String(connector.total),
      pricePerKwh: String(station.pricePerKwh),
    });
    setError("");
  }

  function cancelEditing() {
    setEditingStation(null);
    setForm(initialForm);
  }

  async function saveStation(event) {
    event.preventDefault();
    setSaving(true);
    setError("");
    const total = Number(form.total);
    const firstConnector = {
      type: form.type.trim(),
      powerKw: Number(form.powerKw),
      available: editingStation
        ? Math.min(editingStation.connectors[0].available, total)
        : total,
      total,
    };
    const station = {
      name: form.name.trim(),
      address: form.address.trim(),
      openingHours: form.openingHours.trim(),
      userNotes: form.userNotes
        .split(/\r?\n/)
        .map((note) => note.trim())
        .filter(Boolean),
      lat: Number(form.lat),
      lng: Number(form.lng),
      connectors: editingStation
        ? [firstConnector, ...editingStation.connectors.slice(1)]
        : [firstConnector],
      pricePerKwh: Number(form.pricePerKwh),
    };

    try {
      await apiRequest(
        editingStation ? `/stations/${editingStation._id}` : "/stations",
        {
          method: editingStation ? "PATCH" : "POST",
          body: JSON.stringify(station),
        },
      );
      cancelEditing();
      await loadStations();
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setSaving(false);
    }
  }

  async function updateStatus(station) {
    const status = station.status === "open" ? "closed" : "open";
    setError("");
    try {
      await apiRequest(`/stations/${station._id}`, {
        method: "PATCH",
        body: JSON.stringify({ status }),
      });
      await loadStations();
    } catch (requestError) {
      setError(requestError.message);
    }
  }

  async function deleteStation(station) {
    if (!window.confirm(`Remove "${station.name}" from the station list?`)) return;
    setError("");
    try {
      await apiRequest(`/stations/${station._id}`, { method: "DELETE" });
      await loadStations();
    } catch (requestError) {
      setError(requestError.message);
    }
  }

  return (
    <div className="app-shell">
      <aside className="sidebar">
        <a className="brand" href="/" aria-label="Electric Track admin home">
          <span className="brand-mark">E</span>
          <span>electric<span className="brand-light">track</span></span>
        </a>
        <div className="side-label">WORKSPACE</div>
        <a className="nav-item active" href="#dashboard"><span>▦</span> Dashboard</a>
        <a className="nav-item" href="#stations"><span>⌖</span> Stations</a>
        <div className="sidebar-note">
          <span className="live-dot" />
          <div><strong>Station network</strong><small>Management console</small></div>
        </div>
        <div className="sidebar-footer">ELECTRIC TRACK <span>ADMIN</span></div>
      </aside>

      <main className="main-content" id="dashboard">
        <header className="topbar">
        <div className="breadcrumbs">Workspace <span>/</span> Dashboard</div>
          <div className="admin-profile"><span className="avatar">ET</span><span>Admin</span></div>
        </header>

        <section className="page-heading">
          <div>
            <div className="eyebrow">ELECTRIC TRACK</div>
            <h1>Dashboard</h1>
            <p>Overview of your EV charging network.</p>
          </div>
          <button className="secondary-button" onClick={loadStations} disabled={loading}>
            <span aria-hidden="true">↻</span> Refresh
          </button>
        </section>

        {error && <div className="alert" role="alert"><strong>Request failed:</strong> {error}</div>}

        <section className="stat-grid" aria-label="Station network summary">
          <StatCard label="Total stations" value={totals.count} icon="⌖" tone="green" />
          <StatCard label="Open locations" value={totals.open} icon="↗" tone="blue" />
          <StatCard label="Available ports" value={totals.available} icon="ϟ" tone="amber" />
          <StatCard label="Total ports" value={totals.plugs} icon="▤" tone="violet" />
        </section>

        <section className="content-grid">
          <div className="panel station-panel" id="stations">
            <div className="panel-heading">
              <div><h2>Station directory</h2><p>Locations visible to EV drivers</p></div>
              <span className="count-pill">{stations.length} total</span>
            </div>
            {loading ? (
              <div className="empty-state">Loading stations…</div>
            ) : stations.length === 0 ? (
              <div className="empty-state">No stations yet. Add the first location using the form.</div>
            ) : (
              <div className="station-list">
                {stations.map((station) => (
                  <StationRow
                    key={station._id}
                    station={station}
                    onEdit={() => startEditing(station)}
                    onToggle={() => updateStatus(station)}
                    onDelete={() => deleteStation(station)}
                  />
                ))}
              </div>
            )}
          </div>

          <div className="panel add-panel">
            <div className="panel-heading">
              <div>
                <h2>{editingStation ? "Edit station" : "Add a station"}</h2>
                <p>{editingStation ? "Update this location" : "Enter the location and charger details"}</p>
              </div>
              <span className="add-icon">+</span>
            </div>
            <form onSubmit={saveStation} className="station-form">
              <label>Station name<input name="name" value={form.name} onChange={updateForm} placeholder="e.g. Central Plaza Hub" required maxLength="120" /></label>
              <label>Street address<input name="address" value={form.address} onChange={updateForm} placeholder="Street, city" required maxLength="300" /></label>
              <label>Available hours<input name="openingHours" value={form.openingHours} onChange={updateForm} placeholder="e.g. Open 24 hours" required maxLength="100" /></label>
              <label>User notes<textarea name="userNotes" value={form.userNotes} onChange={updateForm} placeholder="Add one note per line" rows="2" /></label>
              <div className="form-row">
                <label>Latitude<input name="lat" type="number" min="-90" max="90" step="any" value={form.lat} onChange={updateForm} required /></label>
                <label>Longitude<input name="lng" type="number" min="-180" max="180" step="any" value={form.lng} onChange={updateForm} required /></label>
              </div>
              <div className="form-row">
                <label>Connector type<input name="type" value={form.type} onChange={updateForm} placeholder="CCS2" required /></label>
                <label>Power (kW)<input name="powerKw" type="number" min="1" step="1" value={form.powerKw} onChange={updateForm} required /></label>
              </div>
              <div className="form-row">
                <label>Ports<input name="total" type="number" min="1" step="1" value={form.total} onChange={updateForm} required /></label>
                <label>Price per kWh<input name="pricePerKwh" type="number" min="0" step="0.01" value={form.pricePerKwh} onChange={updateForm} required /></label>
              </div>
              <button className="primary-button" type="submit" disabled={saving}>
                {saving ? "Saving station…" : editingStation ? "Save changes" : "＋  Add station"}
              </button>
              {editingStation && (
                <button
                  className="secondary-button"
                  type="button"
                  onClick={cancelEditing}
                  disabled={saving}
                >
                  Cancel edit
                </button>
              )}
            </form>
          </div>
        </section>
        <footer className="page-footer">Electric Track <span>·</span> EV charging network management</footer>
      </main>
    </div>
  );
}

function StatCard({ label, value, icon, tone }) {
  return (
    <article className="stat-card">
      <div className={`stat-icon ${tone}`}>{icon}</div>
      <div><div className="stat-label">{label}</div><div className="stat-value">{value}</div></div>
      <div className="stat-caption">Live network data</div>
    </article>
  );
}

function StationRow({ station, onEdit, onToggle, onDelete }) {
  const connectors = station.connectors
    .map((connector) => `${connector.type} · ${connector.powerKw} kW`)
    .join(", ");
  const available = station.connectors.reduce((sum, connector) => sum + connector.available, 0);

  return (
    <article className="station-row">
      <div className="station-pin">⌖</div>
      <div className="station-info">
        <div className="station-name-line">
          <h3>{station.name}</h3>
          <span className={`status-badge ${station.status}`}>{station.status}</span>
        </div>
        <p>{station.address}</p>
        <div className="station-meta">{connectors} <span>·</span> {available} ports available</div>
      </div>
      <div className="row-actions">
        <button className="text-button" onClick={onEdit}>Edit</button>
        <button className="text-button" onClick={onToggle}>
          {station.status === "open" ? "Close" : "Open"}
        </button>
        <button className="delete-button" onClick={onDelete} aria-label={`Delete ${station.name}`}>×</button>
      </div>
    </article>
  );
}

export default App;
