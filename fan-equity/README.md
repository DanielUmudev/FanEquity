# Fan Equity

## Overview
Fan Equity is a revolutionary sports team tokenization platform that enables fans to own fractional shares of their favorite teams. The contract facilitates transparent revenue sharing, democratic governance participation, and creates a direct financial relationship between teams and their supporters.

## Features

### Team Tokenization
- Create tokenized representations of sports teams
- Define total token supply and pricing
- Set configurable token sale duration
- Rich metadata including logo, sport type, and founding year
- Automatic holder registry management

### Token Operations
- Purchase team tokens during sale period
- Transfer tokens between holders
- Real-time balance tracking
- Support for up to 200 holders per team
- Ownership percentage calculation

### Revenue Distribution
- Team owners can distribute profits to token holders
- Proportional revenue sharing based on token holdings
- Claim-based distribution system to prevent double-claiming
- Complete distribution history tracking
- Per-token share calculation

### Team Management
- Owner-controlled team status (active/inactive)
- Extendable token sale periods
- Revenue tracking and analytics
- Holder demographics tracking

### Financial Tracking
- Total revenue accumulated per team
- Tokens sold vs total supply monitoring
- Price per token configuration
- Platform fee management

## Core Functions

### Read-Only Functions
- `get-team-info`: Retrieve complete team details
- `get-team-metadata`: Get extended team information
- `get-token-balance`: Check holder's token balance
- `get-distribution-info`: View revenue distribution details
- `has-claimed`: Check if holder claimed a distribution
- `get-team-holders`: List all holders of a team
- `get-total-teams`: Total tokenized teams
- `calculate-ownership-percentage`: Calculate holder's ownership stake

### Public Functions
- `tokenize-team`: Create a new tokenized team with full metadata
- `purchase-tokens`: Buy team tokens during sale period
- `transfer-tokens`: Transfer tokens to another holder
- `distribute-revenue`: Create revenue distribution event (owner only)
- `claim-revenue`: Claim proportional share from distribution
- `update-team-status`: Enable/disable team (owner only)
- `extend-sale`: Extend token sale period (owner only)
- `update-platform-fee`: Adjust platform fee (admin only)

## Use Cases

### Fan Engagement
- Fans become actual stakeholders in their favorite teams
- Direct financial participation in team success
- Enhanced loyalty through ownership
- Community building among token holders

### Revenue Sharing
- Share merchandise sales with fans
- Distribute ticket revenue proportionally
- Share sponsorship proceeds
- Playoff and championship bonuses

### Fundraising
- Raise capital for team operations
- Fund stadium improvements
- Finance player acquisitions
- Support youth development programs

### Governance
- Token-weighted voting on team decisions
- Jersey design selection
- Community event planning
- Charitable initiative selection

### Investment
- Secondary market trading opportunities
- Portfolio diversification across multiple teams
- Long-term value appreciation potential
- Collectible team tokens

## Technical Architecture

### Team Structure
Each tokenized team includes:
- Name and symbol identification
- Owner and creation timestamp
- Total supply and tokens sold
- Price per token and total revenue
- Sale end block and active status

### Token Balances
Tracks individual holder positions:
- Team ID and holder principal mapping
- Real-time balance updates
- Transfer history support

### Metadata Layer
Extended team information:
- UTF-8 description (256 chars)
- Logo URI for visual identity
- Sport type classification
- Founding year for history

### Revenue System
Distribution mechanism:
- Amount and timestamp tracking
- Per-token share calculation
- Claim tracking to prevent fraud
- Total holders count

### Holder Registry
Maintains up to 200 holders per team:
- Automatic registration on first purchase
- Transfer recipient auto-addition
- Duplicate prevention

## Security Features
- Owner-only revenue distribution
- Sale period enforcement
- Balance validation on transfers
- Double-claim prevention
- Platform fee caps (max 10%)
- Supply limit enforcement

## Workflow Examples

### Tokenizing a Team
1. Team owner calls `tokenize-team` with details
2. Contract creates token with supply and price
3. Sale period begins automatically
4. Fans purchase tokens until sale ends or supply exhausted

### Revenue Distribution
1. Team owner distributes revenue amount
2. System calculates per-token share
3. Holders claim their proportional share
4. Claims tracked to prevent duplicates

### Token Trading
1. Holder transfers tokens to another address
2. Recipient automatically added to holder list
3. Balances updated atomically
4. Transfer recorded for transparency

## Economics

### Token Pricing
- Fixed price per token during sale
- Owner-determined based on valuation
- Secondary market price discovery post-sale

### Revenue Sharing
- Proportional to token holdings
- Claim-based for gas efficiency
- No time limit on claiming
- Historical distribution tracking

### Platform Fees
- Configurable percentage (max 10%)
- Applied to token sales
- Admin-controlled adjustment
- Transparent fee structure

## Future Enhancements
- Voting mechanisms for governance
- Dividend automation
- Token staking for enhanced rewards
- Performance-based bonuses
- NFT integration for memorabilia
- Multi-team portfolio management
- Lending and borrowing against tokens
- Oracle integration for real-time stats
- Cross-team tournaments and competitions
- Season pass benefits for holders