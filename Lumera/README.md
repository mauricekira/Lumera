# Lumera 🎬

**A Decentralized Movie Production Platform with Scene-Based Releases and Community-Driven Approval**

Lumera revolutionizes film production by creating a transparent, blockchain-based platform where filmmakers can secure funding, produce content scene-by-scene, and engage directly with their audience through a democratic screening and approval process.

## 🌟 Overview

Lumera transforms traditional film financing and production by:
- **Decentralizing Film Funding**: Audience members invest directly in projects they want to see
- **Scene-by-Scene Production**: Films are produced incrementally with transparent budget allocation
- **Community Governance**: Audience votes determine which projects get "greenlit" for full production
- **Transparent Process**: All investments, budgets, and decisions are recorded on the blockchain

## 🔧 Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, Lumera ensures:
- **Immutable Records**: All film data, investments, and decisions are permanently recorded
- **Trustless Operations**: Smart contracts automatically handle fund transfers and approvals
- **Community Consensus**: Democratic voting system based on investment weight
- **Transparent Budgeting**: Every scene's budget and expenditure is publicly visible

## 📋 Key Features

### For Filmmakers (Directors)
- **Submit Film Treatments**: Present your vision with title, screenplay, budget, and scene breakdown
- **Scene-by-Scene Production**: Film scenes individually with dedicated budgets
- **Upload Footage**: Share completed scenes with the community
- **Receive Funding**: Get paid automatically upon scene completion and approval

### For Audiences (Investors)
- **Direct Investment**: Fund projects you believe in with STX tokens
- **Voting Rights**: Your investment determines your influence in approval decisions
- **Early Access**: See scenes as they're completed during production
- **Transparent ROI**: Track exactly how your investment is being used

### For Producers (Executive Roles)
- **Quality Control**: Approve scene payments and monitor production progress
- **Platform Oversight**: Ensure projects meet quality and timeline standards
- **Fund Distribution**: Manage the release of funds to directors

## 🎯 How It Works

### 1. Film Treatment Submission
Directors submit their project with:
- **Film Title** (minimum 8 characters)
- **Genre & Screenplay** (minimum 20 characters)
- **Total Budget** (up to 900M STX)
- **Scene Count** (1-12 scenes)

### 2. Community Screening Period
- **Duration**: ~12.5 days (1,200 blocks)
- **Minimum Investment**: 400 STX per audience member
- **Voting**: Investors cast "applaud" or "boo" votes
- **Weight**: Voting power proportional to investment amount

### 3. Greenlight Decision
- **Approval Threshold**: 68% audience approval required
- **Automatic Calculation**: Smart contract determines outcome
- **Status**: Projects become "GREENLIT" or "SHELVED"

### 4. Scene Production
- **Sequential Filming**: Scenes must be completed in order
- **Budget Allocation**: Each scene has individual budget
- **Footage Upload**: Directors share completed scenes
- **Payment Release**: Funds released upon scene completion

### 5. Film Completion
- **Final Status**: Films become "BLOCKBUSTER" upon completion
- **Community Engagement**: Ongoing interaction throughout production
- **Transparent Records**: Complete production history preserved

## 🏗️ Smart Contract Functions

### Public Functions

#### `submit-film-treatment`
Submit a new film project for community consideration
```clarity
(submit-film-treatment 
  "Film Title" 
  "Genre and screenplay description..." 
  u1000000 ;; budget in STX
  u8)      ;; number of scenes
```

#### `cast-audience-review`
Invest in a project and cast your vote
```clarity
(cast-audience-review 
  u1     ;; film-id
  true   ;; applaud (true) or boo (false)
  u1000) ;; investment amount in STX
```

#### `shoot-scene`
Start production on a specific scene
```clarity
(shoot-scene 
  u1                    ;; film-id
  u0                    ;; scene-id
  u100000              ;; scene budget
  "Scene script...")   ;; scene description
```

#### `upload-scene-footage`
Share completed scene footage
```clarity
(upload-scene-footage 
  u1                              ;; film-id
  u0                              ;; scene-id
  "https://footage-url.com/...")  ;; footage link
```

#### `release-scene-payment`
Release payment for completed scene (executive producer only)
```clarity
(release-scene-payment u1 u0) ;; film-id, scene-id
```

### Read-Only Functions

#### `get-film`
Retrieve complete film information
```clarity
(get-film u1) ;; film-id
```

#### `get-greenlight-decision`
Check if a film has been approved by the community
```clarity
(get-greenlight-decision u1) ;; film-id
```

#### `get-audience-investment`
View an audience member's investment details
```clarity
(get-audience-investment u1 'SP123...) ;; film-id, audience-address
```

## 📊 Platform Constants

| Parameter | Value | Description |
|-----------|--------|-------------|
| **Minimum Investment** | 400 STX | Required to participate in voting |
| **Screening Period** | 1,200 blocks | ~12.5 days for community review |
| **Approval Threshold** | 68% | Required audience approval for greenlight |
| **Maximum Budget** | 900M STX | Upper limit for film budgets |
| **Maximum Scenes** | 12 | Upper limit for scenes per film |

## 🚀 Getting Started

### Prerequisites
- Stacks wallet with STX tokens
- Access to Stacks blockchain testnet or mainnet
- Clarity development environment (for deployment)

### For Filmmakers
1. **Prepare Your Treatment**: Write compelling title and screenplay summary
2. **Calculate Budget**: Break down total budget and per-scene costs
3. **Submit Treatment**: Use `submit-film-treatment` function
4. **Engage Community**: Promote your project during screening period
5. **Start Production**: Begin filming scenes once greenlit

### For Investors
1. **Browse Projects**: View active film treatments in screening
2. **Research Directors**: Check filmmaker's previous work and reputation  
3. **Make Investment**: Use `cast-audience-review` to fund and vote
4. **Track Progress**: Monitor scene completion and budget usage
5. **Enjoy Content**: Access exclusive footage as scenes complete

### For Developers
1. **Clone Repository**: Get the Lumera smart contract code
2. **Deploy Contract**: Use Clarinet or Stacks CLI
3. **Test Functions**: Verify all operations work correctly
4. **Build Interface**: Create web app for user interactions
5. **Launch Platform**: Deploy on mainnet for production use

## 💡 Use Cases

### Independent Filmmakers
- **Crowdfunding Alternative**: Bypass traditional studio system
- **Community Building**: Develop engaged fan base before release
- **Creative Control**: Maintain artistic vision while securing funding
- **Transparent Process**: Build trust through blockchain transparency

### Film Investors
- **Direct Participation**: Support specific projects rather than studios
- **Early Access**: See content before general release
- **Democratic Voice**: Real influence over which films get made
- **Transparent ROI**: Track exactly how investments are used

### Content Creators
- **Web Series**: Perfect for episodic content creation
- **Documentaries**: Community-funded investigative journalism
- **Educational Content**: Crowdfunded educational film series
- **Experimental Cinema**: Support for innovative filmmaking approaches

## 🔒 Security Features

### Investment Protection
- **Automated Escrow**: Funds held in smart contract until release conditions met
- **Transparent Allocation**: All budget decisions publicly recorded
- **Community Oversight**: Audience members monitor fund usage
- **Executive Approval**: Quality control through producer oversight

### Anti-Fraud Measures
- **Single Vote Rule**: One investment per audience member per film
- **Minimum Thresholds**: Prevent spam with investment minimums
- **Time Locks**: Screening periods prevent rushed decisions
- **Immutable Records**: Blockchain prevents data manipulation

## 🎭 Film Industry Innovation

### Traditional vs. Lumera Model

| Aspect | Traditional | Lumera |
|--------|-------------|---------|
| **Funding** | Studio executives | Community investors |
| **Approval** | Board decisions | Democratic voting |
| **Transparency** | Closed process | Open blockchain |
| **Audience Role** | Passive consumers | Active participants |
| **Budget Control** | Studio oversight | Smart contract automation |
| **Risk Distribution** | Concentrated | Distributed across community |

### Market Opportunities
- **Underserved Genres**: Fund niche content traditional studios won't touch
- **Global Stories**: Support international filmmakers directly
- **Emerging Talent**: Give new directors access to funding
- **Community Content**: Hyperlocal stories with dedicated audiences

## 📈 Roadmap

### Phase 1: Core Platform (Current)
- ✅ Smart contract development
- ✅ Basic film submission and approval
- ✅ Community voting mechanism
- ✅ Scene-by-scene production

### Phase 2: Enhanced Features
- 🔄 Revenue sharing mechanisms
- 🔄 NFT integration for exclusive content
- 🔄 Mobile app development
- 🔄 Video streaming integration

### Phase 3: Ecosystem Expansion
- 📋 Multi-chain deployment
- 📋 International market support
- 📋 Professional filmmaker tools
- 📋 Distribution partnerships

### Phase 4: Industry Integration
- 📋 Traditional studio partnerships
- 📋 Festival circuit integration
- 📋 Theatrical release coordination
- 📋 Awards and recognition system

## 🤝 Contributing

We welcome contributions from:
- **Smart Contract Developers**: Enhance platform security and functionality
- **Frontend Developers**: Build intuitive user interfaces
- **Film Industry Professionals**: Provide domain expertise and feedback
- **Community Managers**: Help grow and moderate the platform
- **Security Auditors**: Ensure platform safety and reliability

### Development Guidelines
1. **Code Quality**: Follow Clarity best practices
2. **Security First**: Prioritize user fund safety
3. **Community Focus**: Design for filmmaker and audience needs
4. **Transparency**: Document all decisions and changes
5. **Testing**: Comprehensive test coverage required

## 📞 Support & Community

### Documentation
- **Smart Contract Reference**: Complete function documentation
- **User Guides**: Step-by-step tutorials for all user types
- **Developer Docs**: Integration guides and API references
- **FAQ**: Common questions and troubleshooting

### Community Channels
- **Discord**: Real-time discussion and support
- **Telegram**: Announcements and quick updates  
- **Reddit**: Long-form discussions and feedback
- **Twitter**: News, updates, and community highlights
