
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
      "Content-Type": "application/json; charset=utf-8"
    }
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "OPTIONS") {
      return new Response(null, {
        status: 204,
        headers: corsHeaders
      });
    }

    if (url.pathname === "/api/health" && request.method === "GET") {
      return json({
        success: true,
        service: "JESUS FOREVER MINISTRY INTERNATIONAL",
        platform: "JFM",
        status: "online",
        version: "1.0.0"
      });
    }

    if (url.pathname === "/api/" && request.method === "GET") {
      return json({
        success: true,
        message: "Welcome to the JFM API",
        service: "JESUS FOREVER MINISTRY INTERNATIONAL"
      });
    }

    return json({
      success: false,
      message: "API endpoint not found"
    }, 404);
  }
};
