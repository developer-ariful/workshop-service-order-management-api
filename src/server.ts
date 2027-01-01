import "dotenv/config.js";
import app from "./app.js";

const port = Number(process.env.PORT || 5000);

app.listen(port, () => {
  console.log(`API server running on port ${port}`);
});
