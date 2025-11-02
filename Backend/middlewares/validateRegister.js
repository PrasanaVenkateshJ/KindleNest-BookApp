import { body, validationResult } from "express-validator";

export const registerValidationRules = [
  body("name").notEmpty().withMessage("Name is required"),

  body("phone")
    .isLength({ min: 10, max: 10 })
    .withMessage("Phone should be 10 digits"),

  body("email").isEmail().withMessage("Invalid email").normalizeEmail(),

  body("password")
    .isLength({ min: 8 })
    .withMessage("Password must be at least 8 characters"),

  body("confirmPassword").custom((value, { req }) => {
    if (value !== req.body.password) {
      throw new Error("Passwords do not match");
    }
    return true;
  }),
];

export const validateRegister = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  next();
};
