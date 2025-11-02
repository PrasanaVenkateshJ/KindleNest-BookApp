const mongoose = require("mongoose");

const BookSchema = new mongoose.Schema(
  {
    title: { type: String, required: true },
    ownerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    location: { type: String, required: true }, // Pickup address
    contactNumber: { type: String, required: true }, // Contact number
    image: { type: String, default: "" }, // Single image URL
    description: { type: String, default: "" },
    free: { type: Boolean, default: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model("Book", BookSchema);
