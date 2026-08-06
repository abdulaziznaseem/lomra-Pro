/**
 * Geography helpers. Distances are km throughout the app.
 *
 * PostgREST returns `geography` columns as GeoJSON when the column is selected
 * directly, and accepts WKT (`SRID=4326;POINT(lng lat)`) on write. The
 * generated types call these columns `unknown`, so everything crossing that
 * boundary goes through here.
 */

export type LatLng = { lat: number; lng: number };

type GeoJsonPoint = {
  type: "Point";
  /** GeoJSON is [longitude, latitude] — the opposite order to most UI code. */
  coordinates: [number, number];
};

/** Encodes a point for insert/update on a `geography(Point, 4326)` column. */
export function toGeography({ lat, lng }: LatLng): string {
  return `SRID=4326;POINT(${lng} ${lat})`;
}

/** Reads a `geography(Point, 4326)` column back into a `LatLng`. */
export function fromGeography(value: unknown): LatLng | null {
  if (!value || typeof value !== "object") return null;

  const point = value as Partial<GeoJsonPoint>;
  if (point.type !== "Point" || !Array.isArray(point.coordinates)) return null;

  const [lng, lat] = point.coordinates;
  if (typeof lat !== "number" || typeof lng !== "number") return null;

  return { lat, lng };
}

/**
 * Straight-line distance in km. For display only — the database does the real
 * filtering and ordering with `st_dwithin` / `st_distance`.
 */
export function distanceKm(a: LatLng, b: LatLng): number {
  const EARTH_RADIUS_KM = 6371;
  const toRad = (deg: number) => (deg * Math.PI) / 180;

  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;

  return 2 * EARTH_RADIUS_KM * Math.asin(Math.sqrt(h));
}

/** "400 m", "1.2 km", "8 km" */
export function formatDistanceKm(km: number): string {
  if (km < 1) return `${Math.round(km * 1000)} m`;
  if (km < 10) return `${km.toFixed(1)} km`;
  return `${Math.round(km)} km`;
}

/** "GHS 45.00" */
export function formatPrice(amount: number, currency = "GHS"): string {
  return new Intl.NumberFormat("en-GH", {
    style: "currency",
    currency,
  }).format(amount);
}
