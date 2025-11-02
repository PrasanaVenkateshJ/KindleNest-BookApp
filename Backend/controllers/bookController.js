// controllers/bookController.js
const Book = require("../models/Book");
const User = require("../models/User"); // make sure you have a User model

const HOST = "http://ANAND.local:5000"; // your backend IP

// GET all books
const getBooks = async (req, res) => {
  try {
    // Fetch all books and populate owner name
    const books = await Book.find()
      .populate("ownerId", "name email") // populate owner info
      .sort({ createdAt: -1 });

    const booksResponse = books.map((book) => ({
      id: book._id,
      title: book.title,
      owner: book.ownerId ? book.ownerId.name : "Unknown", // populate owner name
      ownerId: book.ownerId ? book.ownerId._id : null,
      location: book.location,
      image:
        book.images && book.images.length ? `${HOST}${book.images[0]}` : "",
      description: book.description || "",
      free: book.free,
      createdAt: book.createdAt,
    }));

    res.json(booksResponse);
  } catch (error) {
    console.error("Get books error:", error);
    res.status(500).json({ message: "Failed to fetch books" });
  }
};

// POST add new book
const addBook = async (req, res) => {
  try {
    const { title, ownerId, location, images, description, free } = req.body;

    if (!title || !ownerId || !location) {
      return res.status(400).json({ message: "Missing required fields" });
    }

    // Optional: verify that owner exists
    const owner = await User.findById(ownerId);
    if (!owner) {
      return res.status(400).json({ message: "Invalid owner ID" });
    }

    const newBook = new Book({
      title,
      ownerId, // store as reference to User
      location,
      images: images || [], // array of image paths
      description: description || "",
      free: free !== undefined ? free : true,
      createdAt: new Date(),
    });

    await newBook.save();

    res.status(201).json({
      id: newBook._id,
      title: newBook.title,
      owner: owner.name,
      ownerId: owner._id,
      location: newBook.location,
      image: newBook.images.length ? `${HOST}${newBook.images[0]}` : "",
      description: newBook.description,
      free: newBook.free,
      createdAt: newBook.createdAt,
    });
  } catch (error) {
    console.error("Add book error:", error);
    res.status(500).json({ message: "Failed to add book" });
  }
};

module.exports = {
  getBooks,
  addBook,
};
