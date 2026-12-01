import { describe, expect, it } from "vitest";
import { ALTSTORE_SOURCE_URL, handleAltStore } from "../src/altstore";

const req = (method = "GET") => new Request("https://bbu.test/altstore.json", { method });

describe("/altstore.json", () => {
  it("serves the latest release's source as JSON", async () => {
    let asked = "";
    const res = await handleAltStore(req(), async (url) => {
      asked = url;
      return new Response('{"name":"BetterBetterUntis","apps":[]}');
    });
    expect(asked).toBe(ALTSTORE_SOURCE_URL);
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toContain("application/json");
    expect(res.headers.get("access-control-allow-origin")).toBe("*");
    expect(await res.json()).toEqual({ name: "BetterBetterUntis", apps: [] });
  });

  it("answers 502 when GitHub has no source or sends something else", async () => {
    for (const upstream of [
      async () => new Response("Not Found", { status: 404 }),
      async () => new Response("<html>"),
      async () => {
        throw new Error("offline");
      },
    ]) {
      const res = await handleAltStore(req(), upstream);
      expect(res.status).toBe(502);
    }
  });

  it("refuses other methods", async () => {
    const res = await handleAltStore(req("POST"), async () => new Response("{}"));
    expect(res.status).toBe(405);
  });

  it("HEAD has no body", async () => {
    const res = await handleAltStore(req("HEAD"), async () => new Response("{}"));
    expect(res.status).toBe(200);
    expect(await res.text()).toBe("");
  });
});
