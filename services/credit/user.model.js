const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    creditScore: {
        type: Number,
        default: 300 // Baseline score
    },
    activeLoanCount: {
        type: Number,
        default: 0
    },
    // Other fields like password, tier (calculated), etc.
}, { timestamps: true });

// Virtual for Tier calculation
userSchema.virtual('tier').get(function () {
    if (this.creditScore >= 1500) return 'Platinum';
    if (this.creditScore >= 900) return 'Gold';
    if (this.creditScore >= 500) return 'Silver';
    return 'Bronze';
});

// Virtual for Discount calculation
userSchema.virtual('discount').get(function () {
    if (this.creditScore >= 1500) return 0.20; // 20%
    if (this.creditScore >= 900) return 0.15; // 15%
    if (this.creditScore >= 500) return 0.10; // 10%
    return 0.05; // Baseline 5% 
});

module.exports = mongoose.model('User', userSchema);
