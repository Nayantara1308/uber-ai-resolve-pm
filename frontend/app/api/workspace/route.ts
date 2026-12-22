import { getVercelOidcToken } from "@vercel/oidc";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";
export const maxDuration = 120;

export async function POST(request: Request) {
  const api = process.env.RESOLVE_API;

  if (!api) {
    return Response.json(
      { detail: "Backend unavailable" },
      { status: 503 }
    );
  }

  try {
    const headers = new Headers();

    for (const name of ["content-type", "origin", "cookie"]) {
      const value = request.headers.get(name);
      if (value) headers.set(name, value);
    }

    if (process.env.VERCEL === "1") {
      const token = await getVercelOidcToken();
      headers.set("x-vercel-trusted-oidc-idp-token", token);
    }

    const upstream = await fetch(
      `${api.replace(/\/+$/, "")}/workspace`,
      {
        method: "POST",
        headers,
        body: await request.text(),
        cache: "no-store",
        redirect: "error",
        signal: AbortSignal.timeout(75000),
      }
    );

    const responseHeaders = new Headers({
      "Cache-Control": "private, no-store",
    });

    for (const name of ["content-type", "server-timing"]) {
      const value = upstream.headers.get(name);
      if (value) responseHeaders.set(name, value);
    }

    for (const cookie of upstream.headers.getSetCookie()) {
      responseHeaders.append("Set-Cookie", cookie);
    }

    return new Response(upstream.body, {
      status: upstream.status,
      headers: responseHeaders,
    });
  } catch {
    return Response.json(
      { detail: "Backend unavailable" },
      {
        status: 503,
        headers: { "Cache-Control": "no-store" },
      }
    );
  }
}
