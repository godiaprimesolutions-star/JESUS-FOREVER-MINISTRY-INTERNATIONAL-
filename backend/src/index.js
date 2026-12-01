
const json = (data, status = 200) =>
  new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store"
    }
  });

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    // API health check and database connection test
    if (path === "/api/health" && request.method === "GET") {
      try {
        if (!env.DB) {
          return json({
            ok: false,
            service: "JFM API",
            database: "not configured",
            message: "The D1 binding named DB is missing."
          }, 503);
        }

        await env.DB.prepare("SELECT 1 AS connected").first();

        return json({
          ok: true,
          service: "JESUS FOREVER MINISTRY INTERNATIONAL",
          database: "connected",
          status: "healthy"
        });
      } catch (error) {
        return json({
          ok: false,
          service: "JFM API",
          database: "connection failed",
          message: "The database health check failed."
        }, 503);
      }
    }

    // Reject unknown API routes
    if (path.startsWith("/api/")) {
      return json({
        ok: false,
        error: "API endpoint not found"
      }, 404);
    }

    return json({
      ok: true,
      service: "JFM API",
      message: "Worker is running."
    });
  }
};
