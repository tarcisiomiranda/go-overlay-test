import { serve } from "bun";
import { existsSync } from "fs";
import { join } from "path";

const PORT = 3000;
const DIST_DIR = "/app/frontend/dist";

serve({
  port: PORT,
  hostname: "0.0.0.0",

  async fetch(req) {
    const url = new URL(req.url);
    let filePath = join(DIST_DIR, url.pathname);

    if (url.pathname === "/" || !existsSync(filePath) || filePath.endsWith("/")) {
      filePath = join(DIST_DIR, "index.html");
    }

    try {
      const file = Bun.file(filePath);

      if (await file.exists()) {
        return new Response(file);
      }

      const indexFile = Bun.file(join(DIST_DIR, "index.html"));
      return new Response(indexFile, {
        headers: { "Content-Type": "text/html" }
      });
    } catch (error) {
      return new Response("Not Found", { status: 404 });
    }
  },
});

console.log(`Server running at http://0.0.0.0:${PORT}/`);
console.log(`Serving files from ${DIST_DIR}`);
