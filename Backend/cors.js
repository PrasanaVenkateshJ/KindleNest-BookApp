const cors = require("cors");

const corsOptions = {
  origin: [
    "http://localhost:3000", 
    "https://your-live-app-domain.com"
  ],
  methods: [
    "GET", "POST", "PUT", "DELETE", "HEAD", "OPTIONS"
  ],
  allowedHeaders: [
    "Content-Type", "Authorization"
  ],
  maxAge: 3600, // Express cors uses maxAge instead of maxAgeSeconds
};

// Place this after app creation and before routes
app.use(cors(corsOptions));
app.options("*", cors(corsOptions));
