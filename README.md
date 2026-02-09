A decentralized marketplace where tour guides tokenize their travel packages and tourists provide verified on-chain feedback after completing their experiences.

## Overview

This platform bridges the gap between local tour operators and global travelers by creating a transparent, trustless system for booking and reviewing tourism experiences. Tour guides mint their packages as digital assets, set pricing, manage availability, and receive direct payments. Tourists book experiences, complete them, and leave immutable ratings that build reputation over time.

## Core Features

### For Tour Guides
- **Package Tokenization**: Convert tour offerings into blockchain-based listings with unique identifiers
- **Pricing Control**: Set and modify package prices in STX tokens
- **Availability Management**: Enable or disable packages based on capacity and schedule
- **Revenue Collection**: Direct payment reception upon tourist bookings
- **Reputation Building**: Accumulate verified ratings from actual participants

### For Tourists
- **Browse Packages**: View all available tour offerings with complete details
- **Secure Booking**: Reserve experiences with on-chain payment protection
- **Verified Reviews**: Submit ratings only after completing booked experiences
- **Transparent History**: Track all bookings and submitted feedback

### Platform Features
- **Reputation System**: Automated calculation of guide ratings based on tourist feedback
- **Booking Verification**: Ensures only actual participants can leave reviews
- **Package Management**: Complete lifecycle management from creation to completion
- **Payment Processing**: Automated STX transfers between tourists and guides

## Technical Architecture

### Data Structures

**Tour Packages**: Each package contains guide address, title, description, pricing, availability status, and cumulative ratings.

**Bookings**: Records link tourists to specific packages with completion status tracking.

**Ratings**: Verified feedback from tourists post-experience, permanently stored on-chain.

### Smart Contract Functions

**Administrative Functions**
- Package creation with full metadata
- Price updates for existing packages
- Availability toggling (active/inactive status)

**Tourist Functions**
- Package booking with STX payment
- Experience completion marking
- Rating submission for completed bookings

**Query Functions**
- Package detail retrieval
- Guide rating calculation
- Booking history access
- Package listing for guides

## Usage Flow

1. **Guide Onboarding**: Tour operator creates packages with descriptions, pricing, and details
2. **Tourist Discovery**: Travelers browse available packages and review guide ratings
3. **Booking Process**: Tourist reserves package, payment held in contract temporarily before transfer to guide
4. **Experience Delivery**: Guide conducts tour or travel experience
5. **Completion**: Tourist marks experience as complete after participation
6. **Feedback Loop**: Tourist submits rating (1-5 stars) for the completed experience
7. **Reputation Update**: Guide's overall rating automatically recalculates based on new feedback

## Security Considerations

- Only package owners can modify their listings
- Tourists can only rate bookings they actually made
- Ratings locked to completed experiences only
- Payment transfers execute atomically during booking
- All state changes validated through assertions

## Development Setup

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
cd tourism-marketplace
clarinet check
```

### Testing

```bash
clarinet test
```

## Contract Configuration

See `Clarinet.toml` for contract deployment settings and network configurations.

## Future Enhancements

Potential expansions include multi-day package support, cancellation policies, refund mechanisms, guide certification systems, seasonal pricing, group booking discounts, and integration with off-chain travel services.

## License

This project is provided as-is for educational and commercial use in blockchain tourism applications.
