const express = require("express");
const router = express.Router();
const path = require("path");
const fs = require("fs");
const mongoose = require("mongoose");
const Book = require("../models/Book");
const User = require("../models/User");

const HOST = "http://127.0.0.1:5000"; // Automatically resolves on LAN

// 🖼️ Upload Image Route
router.post("/upload", async (req, res) => {
  try {
    const base64Image = req.body.base64Image;
    if (!base64Image)
      return res.status(400).json({ message: "No image data received" });

    const matches = base64Image.match(/^data:([A-Za-z-+/]+);base64,(.+)$/);
    if (!matches || matches.length !== 3)
      return res.status(400).json({ message: "Invalid image data" });

    const ext = matches[1].split("/")[1];
    const buffer = Buffer.from(matches[2], "base64");
    const filename = `${Date.now()}.${ext}`;
    const filepath = path.join(__dirname, "../uploads", filename);

    fs.writeFileSync(filepath, buffer);
    res.status(201).json({ url: `/uploads/${filename}` });
  } catch (err) {
    console.error("Image upload error:", err);
    res.status(500).json({ message: "Error saving image" });
  }
});



// DELETE /api/books/:id  — delete a book and its uploaded file (if present)
router.delete("/:id", async (req, res) => {
  try {
    const bookId = req.params.id;
    if (!bookId) return res.status(400).json({ message: "Invalid book id" });

    const book = await Book.findById(bookId);
    if (!book) return res.status(404).json({ message: "Book not found" });

    // if image was stored as a path like /uploads/filename, try to remove file
    if (book.image && book.image.startsWith("/uploads")) {
      const filePath = path.join(__dirname, "..", book.image); // __dirname/routes -> ../uploads/filename
      try {
        if (fs.existsSync(filePath)) {
          fs.unlinkSync(filePath);
        }
      } catch (fsErr) {
        console.warn("Failed to delete image file:", fsErr);
        // continue deletion of DB record even if file removal fails
      }
    }

    await Book.findByIdAndDelete(bookId);

    return res.status(200).json({ message: "Book deleted" });
  } catch (err) {
    console.error("Delete book error:", err);
    return res.status(500).json({ message: "Server error", error: err.message });
  }
});


// 📚 Add Book Route
router.post("/add", async (req, res) => {
  try {
    const {
      ownerId: ownerIdRaw,
      email: ownerEmail,
      title,
      description,
      location,
      contactNumber,
      free,
      image,
    } = req.body;

    // Step 1: Identify the user
    let owner = null;

    if (ownerIdRaw && mongoose.Types.ObjectId.isValid(ownerIdRaw)) {
      owner = await User.findById(ownerIdRaw);
    } else if (ownerEmail) {
      owner = await User.findOne({ email: ownerEmail });
    }

    if (!owner) {
      console.warn("❌ User not found for:", { ownerIdRaw, ownerEmail });
      return res
        .status(400)
        .json({ message: "User not found or invalid owner credentials" });
    }

    // Step 2: Validate required fields
    if (!title || !location || !contactNumber) {
      return res.status(400).json({ message: "Missing required fields" });
    }

    // Step 3: Create and save new book
    const newBook = new Book({
      ownerId: owner._id,
      title,
      description: description || "",
      location,
      contactNumber,
      free: free ?? true,
      image: image || "",
    });

    await newBook.save();

    // Step 4: Respond with populated owner info
    const populatedBook = await Book.findById(newBook._id).populate(
      "ownerId",
      "name email phone"
    );

    res.status(201).json({
      id: populatedBook._id,
      title: populatedBook.title,
      description: populatedBook.description,
      location: populatedBook.location,
      contactNumber: populatedBook.contactNumber,
      free: populatedBook.free,
      image: populatedBook.image ? `${HOST}${populatedBook.image}` : "",
      owner: populatedBook.ownerId
        ? {
            id: populatedBook.ownerId._id,
            name: populatedBook.ownerId.name,
            email: populatedBook.ownerId.email,
            phone: populatedBook.ownerId.phone,
          }
        : null,
      createdAt: populatedBook.createdAt,
    });
  } catch (err) {
    console.error("Add book error:", err);
    res.status(500).json({ message: "Server error", error: err.message });
  }
});

// 📖 Get All Books Route
router.get("/", async (req, res) => {
  try {
    const books = await Book.find()
      .populate("ownerId", "name email phone")
      .sort({ createdAt: -1 })
      .exec();

    const booksResponse = books.map((book) => ({
      id: book._id,
      title: book.title,
      owner: book.ownerId ? book.ownerId.name : "Unknown",
      ownerId: book.ownerId ? book.ownerId._id : null,
      ownerPhone: book.ownerId ? book.ownerId.phone : "N/A",
      ownerEmail: book.ownerId ? book.ownerId.email : "N/A",
      location: book.location,
      contactNumber: book.contactNumber,
      image: book.image ? `${HOST}${book.image}` : "",
      description: book.description || "",
      free: book.free,
      createdAt: book.createdAt,
    }));

    res.json(booksResponse);
  } catch (error) {
    console.error("Get books error:", error);
    res.status(500).json({ message: "Failed to fetch books" });
  }
});

module.exports = router;
