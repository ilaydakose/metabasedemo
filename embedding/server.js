const express = require("express");
const jwt = require("jsonwebtoken");
const path = require("path");

const app = express();
const PORT = process.env.PORT || 3001;

// Metabase bağlantı bilgileri
const METABASE_SITE_URL = process.env.METABASE_EXTERNAL_URL || "http://localhost:3000";
const METABASE_SECRET_KEY = process.env.MB_EMBEDDING_SECRET_KEY || "";

// Statik dosyalar
app.use(express.static(path.join(__dirname, "public")));

// Embed URL üretici endpoint
app.get("/api/embed-url/:type/:id", (req, res) => {
  const { type, id } = req.params;

  if (!METABASE_SECRET_KEY) {
    return res.status(500).json({
      error: "MB_EMBEDDING_SECRET_KEY ayarlanmamış. enable-embedding.sh çalıştırın.",
    });
  }

  const resource = {};
  if (type === "dashboard") {
    resource.dashboard = parseInt(id, 10);
  } else if (type === "question") {
    resource.question = parseInt(id, 10);
  } else {
    return res.status(400).json({ error: "Geçersiz tip. 'dashboard' veya 'question' kullanın." });
  }

  const payload = {
    resource,
    params: {},
    exp: Math.round(Date.now() / 1000) + 60 * 10, // 10 dakika
  };

  const token = jwt.sign(payload, METABASE_SECRET_KEY);
  const embedUrl = `${METABASE_SITE_URL}/embed/${type}/${token}#bordered=true&titled=true`;

  res.json({ embedUrl });
});

// Metabase URL'ini frontend'e ver
app.get("/api/config", (_req, res) => {
  res.json({
    metabaseUrl: METABASE_SITE_URL,
    hasSecretKey: !!METABASE_SECRET_KEY,
  });
});

// Ana sayfa
app.get("/", (_req, res) => {
  res.sendFile(path.join(__dirname, "public", "index.html"));
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`MKK Embedding Demo sunucusu çalışıyor: http://localhost:${PORT}`);
  console.log(`Metabase URL: ${METABASE_SITE_URL}`);
  console.log(`Secret Key: ${METABASE_SECRET_KEY ? "Ayarlanmış ✓" : "Ayarlanmamış ✗"}`);
});
