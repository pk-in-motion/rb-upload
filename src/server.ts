import "dotenv/config";
import express from "express";
import path from "node:path";
import { fileURLToPath } from "node:url";
import {
  objectToFormData,
  postPublishVideoToDailymotion,
} from "./dailymotion.js";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const publicDir = path.resolve(__dirname, "..", "public");

const app = express();
const port = Number(process.env.PORT || 3000);

app.use(express.json());
app.use(express.static(publicDir));

app.get("/api/health", (_req, res) => {
  res.json({ ok: true });
});

app.post("/api/upload", async (req, res) => {
  try {
    const uploadParams = {
      title: String(req.body.title ?? ""),
      description: String(req.body.description ?? ""),
      url: String(req.body.url ?? ""),
      thumbnail_url: String(req.body.thumbnail_url ?? ""),
      channel: String(req.body.channel ?? "tech"),
      language: String(req.body.language ?? "en"),
      is_created_for_kids: String(req.body.is_created_for_kids ?? "false"),
      private: String(req.body.private ?? "false"),
      userId: String(req.body.userId ?? ""),
      tags: String(req.body.tags ?? ""),
    };

    if (!uploadParams.title || !uploadParams.url || !uploadParams.userId) {
      return res.status(400).json({
        error: "title, url, and userId are required",
      });
    }

    const upload = await postPublishVideoToDailymotion(
      new Request("http://localhost/internal-upload"),
      objectToFormData(uploadParams)
    );

    return res.json(upload);
  } catch (error: unknown) {
    const message =
      error instanceof Error ? error.message : "Unknown upload error";
    return res.status(500).json({ error: message });
  }
});

app.listen(port, () => {
  console.log(`Dailymotion upload app running on http://localhost:${port}`);
});
