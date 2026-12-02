const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization"
};

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store"
    }
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    // Handle API preflight requests
    if (path.startsWith("/api/") && request.method === "OPTIONS") {
      return new Response(null, {
        status: 204,
        headers: corsHeaders
      });
    }

    // Check API and D1 database connection
    if (path === "/api/health" && request.method === "GET") {
      try {
        if (!env.DB) {
          return json({
            success: false,
            service: "JESUS FOREVER MINISTRY INTERNATIONAL",
            database: "not configured"
          }, 503);
        }

        await env.DB.prepare("SELECT 1 AS connected").first();

        return json({
          success: true,
          service: "JESUS FOREVER MINISTRY INTERNATIONAL",
          platform: "JFM",
          database: "connected",
          status: "healthy",
          version: "1.0.0"
        });
      } catch (error) {
        return json({
          success: false,
          service: "JFM API",
          database: "connection failed",
          message: "D1 health check failed."
        }, 503);
      }
    }

    // API welcome route
    if (path === "/api/" && request.method === "GET") {
      return json({
        success: true,
        message: "Welcome to the JFM API",
        service: "JESUS FOREVER MINISTRY INTERNATIONAL"
      });
    }

    // Reject unknown API routes
    if (path.startsWith("/api/")) {
      return json({
        success: false,
        message: "API endpoint not found"
      }, 404);
    }

    // Serve the existing JFM website
    return env.ASSETS.fetch(request);
  }
};

