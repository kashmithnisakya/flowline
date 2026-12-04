import { readFileSync } from "node:fs";
import { defineConfig, type Plugin } from "vite";
import react from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";
import jac from "@jac/vite";

// The brand files the document's head names. They stay in assets/brand, where
// the generators in brand/ write them, and are served at /static/brand/.
const BRAND: Record<string, string> = {
    "favicon.svg": "image/svg+xml",
    "og-image.png": "image/png",
};
const brandFile = (name: string) => readFileSync(new URL(`../../assets/brand/${name}`, import.meta.url));

// A link preview needs the image's full address, so index.html says %HOST%
// and the build writes the deployment's origin there (HOST where it is built).
function brand(): Plugin {
    return {
        name: "flowline-brand",
        transformIndexHtml(html) {
            const host = (process.env.HOST || "http://localhost:8000").replace(/\/+$/, "");
            return html.replaceAll("%HOST%", host);
        },
        generateBundle() {
            for (const name of Object.keys(BRAND)) {
                this.emitFile({ type: "asset", fileName: `static/brand/${name}`, source: brandFile(name) });
            }
        },
        configureServer(server) {
            server.middlewares.use((req, res, next) => {
                const name = (req.url || "").split("?")[0].replace("/static/brand/", "");
                if (!(req.url || "").startsWith("/static/brand/") || !(name in BRAND)) {
                    return next();
                }
                res.setHeader("Content-Type", BRAND[name]);
                res.end(brandFile(name));
            });
        },
    };
}

export default defineConfig({
    plugins: [jac(), react(), tailwindcss(), brand()],
});
