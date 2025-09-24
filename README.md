# HikeVault 🥾

> A digital hiking community platform that tracks trail adventures, rewards outdoor exploration, and builds connections between hiking enthusiasts through blockchain technology

[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-purple)](https://stacks.co/)
[![Clarity](https://img.shields.io/badge/Smart_Contract-Clarity-blue)](https://clarity-lang.org/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Outdoor](https://img.shields.io/badge/Focus-Hiking-forestgreen)](https://github.com/yourusername/hikevault)

## Overview

HikeVault transforms hiking into a rewarding community experience by creating a decentralized platform where every trail explored, review written, and outdoor adventure shared contributes to a thriving hiking ecosystem. Adventurers earn HikeVault Trail Tokens (HVT) for completing hikes, contributing trail information, and helping fellow hikers discover amazing outdoor experiences.

### Key Features

- **🗺️ Trail Discovery** - Comprehensive trail registry with difficulty ratings and location data
- **📝 Hike Logging** - Track your adventures with weather conditions and personal notes
- **⭐ Review System** - Community-driven trail reviews and condition reports
- **🏆 Achievement Milestones** - Recognition for exploration accomplishments
- **👤 Hiker Profiles** - Personal adventure tracking and skill progression
- **🌦️ Weather Tracking** - Historical conditions for better trip planning
- **💰 Adventure Rewards** - Token incentives for outdoor activity and community contributions

## Getting Started

### Prerequisites

- [Clarinet CLI](https://github.com/hirosystems/clarinet) installed
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain interactions
- Node.js 16+ (for development and testing)

### Installation

1. Clone the repository
```bash
git clone https://github.com/yourusername/hikevault-stacks
cd hikevault-stacks
```

2. Install dependencies
```bash
clarinet install
```

3. Run tests
```bash
clarinet test
```

4. Deploy to testnet
```bash
clarinet deploy --testnet
```

## Smart Contract Architecture

### Core Components

#### Token Economy (HVT)
- **Token Name**: HikeVault Trail Token
- **Symbol**: HVT
- **Decimals**: 6
- **Max Supply**: 38,000 HVT
- **Philosophy**: Rewarding outdoor exploration and community knowledge sharing

#### Hiking Ecosystem
- **Trail Registry**: Community-maintained database of hiking trails with detailed information
- **Adventure Logging**: Personal hike records with weather conditions and completion status
- **Review Platform**: Community feedback system for trail conditions and experiences
- **Achievement System**: Milestone recognition for exploration accomplishments
- **Hiker Profiles**: Comprehensive outdoor adventure tracking and progression

### Reward Structure

| Activity | HVT Reward | Purpose |
|----------|------------|---------|
| Complete Hike | 1.6 HVT | Full trail completion reward |
| Partial Hike | 0.8 HVT | Encouragement for attempted adventures |
| Trail Review | 2.4 HVT | Community knowledge contribution |
| Milestone Achievement | 7.8 HVT | Recognition for significant accomplishments |

### Data Models

#### Hiker Profile
```clarity
{
  username: (string-ascii 24),
  hiking-style: (string-ascii 12),    // "casual", "moderate", "advanced", "extreme", "family"
  trails-hiked: uint,
  reviews-posted: uint,
  total-distance: uint,               // Cumulative kilometers hiked
  hiker-level: uint,                  // 1-5 experience progression
  join-date: uint
}
```

#### Trail Registry
```clarity
{
  trail-name: (string-ascii 40),
  location: (string-ascii 32),
  difficulty: (string-ascii 8),       // "easy", "moderate", "hard"
  distance-km: uint,
  elevation-gain: uint,               // Meters of elevation change
  submitter: principal,
  hike-count: uint,                   // Community usage statistics
  average-rating: uint                // 1-10 community rating
}
```

#### Adventure Log
```clarity
{
  trail-id: uint,
  hiker: principal,
  hike-duration: uint,                // Minutes spent on trail
  weather-condition: (string-ascii 12), // "sunny", "cloudy", "rainy", "snowy"
  hike-notes: (string-ascii 128),     // Personal observations and experiences
  hike-date: uint,
  completed: bool                     // Full trail completion status
}
```

## Core Functions

### Trail Management

#### `add-trail`
Contribute new trails to the community database
```clarity
(add-trail 
  "Mount Washington Summit Trail" 
  "New Hampshire, USA" 
  "hard" 
  u8 
  u1200)
```

#### `log-hike`
Record your hiking adventures with detailed information
```clarity
(log-hike 
  u1          ;; trail-id
  u180        ;; duration in minutes (3 hours)
  "sunny"     ;; weather conditions
  "Beautiful views at summit, well-marked trail" 
  true)       ;; completed successfully
```

### Community Features

#### `write-review`
Share trail experiences and help fellow hikers
```clarity
(write-review 
  u1 
  u9 
  "Challenging but rewarding hike with incredible panoramic views. Trail well-maintained with clear markers throughout." 
  "excellent")
```

#### `vote-helpful`
Support quality reviews from the community
```clarity
(vote-helpful u1 reviewer-principal)
```

### Profile Customization

#### `update-hiking-style`
Set your hiking preference for better trail matching
```clarity
(update-hiking-style "advanced")
```

#### `update-username`
Personalize your hiking community identity
```clarity
(update-username "TrailBlazer2024")
```

### Achievement System

#### `claim-milestone`
Earn recognition for hiking accomplishments
```clarity
(claim-milestone "explorer-20") ;; For hiking 20+ different trails
(claim-milestone "reviewer-10") ;; For writing 10+ helpful reviews
```

## Hiking Styles & Difficulty Levels

### Hiking Styles
- **Casual**: Leisurely walks and easy nature trails
- **Moderate**: Regular hiking with some challenging terrain
- **Advanced**: Experienced hikers tackling difficult trails
- **Extreme**: Expert-level adventures and technical climbs
- **Family**: Child-friendly trails and group activities

### Trail Difficulties
- **Easy**: Flat terrain, under 5km, minimal elevation gain
- **Moderate**: Some hills, 5-15km, moderate elevation changes
- **Hard**: Steep terrain, 15km+, significant elevation gain

## Weather Conditions & Planning

### Supported Weather Types
- **Sunny**: Clear skies, optimal hiking conditions
- **Cloudy**: Overcast but dry conditions
- **Rainy**: Wet conditions requiring appropriate gear
- **Snowy**: Winter conditions requiring special equipment

### Trail Condition Reporting
- **Excellent**: Well-maintained, clearly marked, no hazards
- **Good**: Minor wear, generally safe and navigable
- **Fair**: Some maintenance needed, possible minor hazards
- **Poor**: Significant issues, use caution or avoid

## API Reference

### Read-Only Functions

```clarity
;; Get hiker profile and statistics
(get-hiker-profile (hiker principal))

;; View trail information and community data
(get-trail (trail-id uint))

;; Check specific hike log details
(get-hike-log (hike-id uint))

;; Read trail reviews and ratings
(get-trail-review (trail-id uint) (reviewer principal))

;; Verify milestone achievements
(get-milestone (hiker principal) (milestone (string-ascii 12)))
```

### Profile Management

```clarity
;; Check token balance
(get-balance (hiker principal))

;; View token supply information
(get-name)
(get-symbol)
(get-decimals)
```

## Adventure Milestones

### Available Achievements

| Milestone | Requirement | Reward | Description |
|-----------|-------------|---------|-------------|
| Explorer-20 | Hike 20 different trails | 7.8 HVT | Trail diversity achievement |
| Reviewer-10 | Write 10 helpful reviews | 7.8 HVT | Community contribution recognition |

### Future Milestone Ideas
- **Distance Warrior**: Complete 100km total hiking distance
- **Peak Bagger**: Summit 10 different mountains
- **Weather Warrior**: Hike in all weather conditions
- **Local Expert**: Contribute 5 trails in your area
- **Helping Hand**: Receive 50+ helpful votes on reviews

## Testing

Run the comprehensive test suite:

```bash
# Run all tests
clarinet test

# Run specific test files
clarinet test tests/trail-registry_test.ts
clarinet test tests/hike-logging_test.ts
clarinet test tests/review-system_test.ts

# Validate contract syntax
clarinet check
```

### Test Coverage
- Trail registration and data validation
- Hike logging with completion tracking
- Review system with rating calculations
- Token distribution and reward mechanics
- Milestone achievement verification
- Profile management and progression

## Safety & Responsible Hiking

### Platform Responsibility
HikeVault promotes safe and responsible outdoor recreation:
- **Trail Condition Updates**: Community reporting helps identify hazards
- **Difficulty Ratings**: Honest assessments help hikers choose appropriate trails
- **Weather Tracking**: Historical conditions aid in trip planning
- **Community Support**: Experienced hikers help newcomers learn safely

### Safety Disclaimers
- Always check current trail conditions before hiking
- Inform someone of your hiking plans and expected return
- Carry appropriate gear for weather and trail conditions
- Respect Leave No Trace principles and local regulations
- Turn back if conditions become unsafe

## Integration Examples

### Mobile Hiking App
```swift
// iOS app integration for trail logging
class TrailLogger {
    func logCompletedHike(trailId: Int, duration: Int, weather: String, notes: String) {
        let contractCall = ContractCall(
            function: "log-hike",
            parameters: [trailId, duration, weather, notes, true]
        )
        stacksService.executeCall(contractCall)
    }
    
    func submitTrailReview(trailId: Int, rating: Int, reviewText: String, condition: String) {
        let contractCall = ContractCall(
            function: "write-review",
            parameters: [trailId, rating, reviewText, condition]
        )
        stacksService.executeCall(contractCall)
    }
}
```

### GPS Device Integration
```python
# Integration with GPS devices for automatic tracking
class GPSTracker:
    def process_completed_hike(self, gps_data):
        trail_match = self.match_trail_from_gps(gps_data.route)
        if trail_match:
            hike_log = {
                'trail_id': trail_match.id,
                'duration': gps_data.duration_minutes,
                'weather': self.get_weather_condition(gps_data.date),
                'notes': f"GPS tracked: {gps_data.distance_km}km",
                'completed': gps_data.route_completed
            }
            return self.blockchain_call('log-hike', hike_log)
```

## Deployment

### Testnet Deployment
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

### Environment Configuration
```toml
# Clarinet.toml
[contracts.hikevault]
path = "contracts/hikevault.clar"
clarity_version = 2

[network.testnet]
node_rpc_address = "https://stacks-node-api.testnet.stacks.co"
```

## Roadmap

### Phase 1 (Current)
- Core trail registry and hike logging
- Basic review system and community features
- Token rewards for outdoor activities

### Phase 2 (Q2 2024)
- Advanced trail search and filtering
- Photo sharing and visual trail guides
- Group hiking coordination features

### Phase 3 (Q3 2024)
- GPS integration and route tracking
- Weather API integration for real-time conditions
- Mobile app with offline trail maps

### Phase 4 (Q4 2024)
- NFT trail badges and rare achievement collectibles
- Gear recommendation and marketplace integration
- Advanced analytics and personalized trail suggestions

## Contributing

We welcome contributions from the hiking community! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Outdoor Safety Disclaimer

HikeVault is designed to enhance hiking experiences through community knowledge sharing. Always prioritize safety over rewards. Check weather conditions, inform others of your plans, carry appropriate gear, and turn back if conditions become unsafe. The platform cannot guarantee trail conditions or safety.

## Support

- **Documentation**: [Wiki](https://github.com/yourusername/hikevault-stacks/wiki)
- **Issues**: [GitHub Issues](https://github.com/yourusername/hikevault-stacks/issues)
- **Community**: [Discord](https://discord.gg/hikevault)
- **Trail Reports**: [Forum](https://forum.hikevault.com)

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Hiking and outdoor recreation communities for guidance
- Trail maintenance organizations and volunteers
- Leave No Trace principles for responsible outdoor ethics

---

**Explore responsibly, share your adventures, earn rewards 🥾**
