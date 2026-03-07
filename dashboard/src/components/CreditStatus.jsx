import React from 'react';
import './CreditStatus.css';

const CreditStatus = ({ score = 300, activeLoans = 0 }) => {
    const getTier = (s) => {
        if (s >= 1500) return 'Platinum';
        if (s >= 900) return 'Gold';
        if (s >= 500) return 'Silver';
        return 'Bronze';
    };

    const getNextTier = (s) => {
        if (s >= 1500) return { label: 'MAX', threshold: 1500 };
        if (s >= 900) return { label: 'Platinum', threshold: 1500 };
        if (s >= 500) return { label: 'Gold', threshold: 900 };
        return { label: 'Silver', threshold: 500 };
    };

    const getDiscount = (s) => {
        if (s >= 1500) return '20%';
        if (s >= 900) return '15%';
        if (s >= 500) return '10%';
        return '5%';
    };

    const tier = getTier(score);
    const nextTier = getNextTier(score);
    const discount = getDiscount(score);
    const progress = Math.min((score / nextTier.threshold) * 100, 100);

    return (
        <div className="credit-status-card">
            <div className="credit-header">
                <div className="tier-badge-container">
                    <span className={`tier-badge ${tier.toLowerCase()}`}>{tier}</span>
                </div>
                <div className="discount-info">
                    <span className="discount-label">Tier Discount</span>
                    <span className="discount-value">{discount}</span>
                </div>
            </div>

            <div className="score-section">
                <h2 className="current-score">{score}</h2>
                <p className="score-label">Credit Points</p>
            </div>

            <div className="progress-section">
                <div className="progress-header">
                    <span>Progress to {nextTier.label}</span>
                    <span>{Math.round(progress)}%</span>
                </div>
                <div className="progress-bar-container">
                    <div className="progress-bar" style={{ width: `${progress}%` }}></div>
                </div>
            </div>

            <div className="active-loans-section">
                <div className="loan-stat">
                    <span className="stat-label">Active Loans</span>
                    <span className={`stat-value ${activeLoans >= 2 ? 'at-limit' : ''}`}>
                        {activeLoans} / 2
                    </span>
                </div>
            </div>
        </div>
    );
};

export default CreditStatus;
