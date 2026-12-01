/**
 * /altstore.json: the AltStore / SideStore source of the latest beta or
 * stable release (written by tool/altstore_source.py in the release
 * workflow and attached to the GitHub release). Fetched from GitHub and
 * cached at the edge for 10 minutes, so a new release shows up shortly
 * after it is published.
 */

export const ALTSTORE_SOURCE_URL =
  "https://github.com/Brandart1/better-betteruntis/releases/latest/download/altstore.json";

const CACHE_SECONDS = 600;

export async function handleAltStore(
  request: Request,
  fetcher: (input: string, init?: RequestInit) => Promise<Response> = fetch,
): Promise<Response> {
  if (request.method !== "GET" && request.method !== "HEAD") {
    return new Response("Method not allowed", { status: 405, headers: { allow: "GET, HEAD" } });
  }
  let upstream: Response;
  try {
    upstream = await fetcher(ALTSTORE_SOURCE_URL, {
      redirect: "follow",
      cf: { cacheTtl: CACHE_SECONDS, cacheEverything: true },
    } as RequestInit);
  } catch {
    return unavailable();
  }
  if (!upstream.ok) return unavailable();
  const body = await upstream.text();
  try {
    JSON.parse(body);
  } catch {
    return unavailable();
  }
  return new Response(request.method === "HEAD" ? null : body, {
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": `public, max-age=${CACHE_SECONDS}`,
      "access-control-allow-origin": "*",
    },
  });
}

function unavailable(): Response {
  return new Response(JSON.stringify({ error: "source unavailable" }), {
    status: 502,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" },
  });
}
