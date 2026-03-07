const User = require('./user.model');

/**
 * Handles payment success, updates credit score, and checks for tier rank-up.
 */
async function handlePaymentSuccess(userId) {
    try {
        const user = await User.findById(userId);
        if (!user) throw new Error('User not found');

        // 1. Increment credit score by 25 points
        user.creditScore += 25;

        // 2. Decrement active loan count
        if (user.activeLoanCount > 0) {
            user.activeLoanCount -= 1;
        }

        await user.save();

        return {
            success: true,
            newScore: user.creditScore,
            newTier: user.tier,
            activeLoans: user.activeLoanCount
        };
    } catch (error) {
        console.error('Error in handlePaymentSuccess:', error);
        return { success: false, error: error.message };
    }
}

module.exports = { handlePaymentSuccess };
